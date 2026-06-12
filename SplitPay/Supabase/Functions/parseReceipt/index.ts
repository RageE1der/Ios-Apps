//
//  index.ts
//  SplitPay
//
//  Created by Kush Patel on 4/8/26.
//
import { createClient } from "npm:@supabase/supabase-js@2";
import { initializeApp, getApps } from "npm:firebase/app";
import { getAI, getTemplateGenerativeModel, GoogleAIBackend } from "npm:firebase/ai";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const firebaseConfig = {
  apiKey: Deno.env.get("FIREBASE_API_KEY"),
  authDomain: Deno.env.get("FIREBASE_AUTH_DOMAIN"),
  projectId: Deno.env.get("FIREBASE_PROJECT_ID"),
  storageBucket: Deno.env.get("FIREBASE_STORAGE_BUCKET"),
  messagingSenderId: Deno.env.get("FIREBASE_MESSAGING_SENDER_ID"),
  appId: Deno.env.get("FIREBASE_APP_ID"),
};

const firebaseApp = getApps().length === 0 ? initializeApp(firebaseConfig) : getApps()[0];
const ai = getAI(firebaseApp, { backend: new GoogleAIBackend() });
const model = getTemplateGenerativeModel(ai);

Deno.serve(async (req) => {
    if (req.method === "OPTIONS") {
        return new Response("ok", { headers: corsHeaders });
    }

    try {
        const authHeader = req.headers.get("Authorization");

        if (!authHeader) {
            return new Response(JSON.stringify({ error: "Missing Authorization Header" }), {
                status: 401,
                headers: { ...corsHeaders, "Content-Type": "application/json" },
            });
        }

        const userClient = createClient(
            Deno.env.get("SUPABASE_URL")!,
            Deno.env.get("SUPABASE_ANON_KEY")!,
            { global: { headers: { Authorization: authHeader } } }
        );

        const token = authHeader.replace("Bearer ", "");
        const { data: { user }, error: authError } = await userClient.auth.getUser(token);

        if (authError || !user) {
            return new Response(JSON.stringify({ error: "Unauthorized" }), {
                status: 401,
                headers: { ...corsHeaders, "Content-Type": "application/json" },
            });
        }

        const getUserTierNLimit = createClient(
            Deno.env.get("SUPABASE_URL")!,
            Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
        );

        const { data: userData, error: userError } = await getUserTierNLimit
            .from("user_plan")
            .select("tier, daily_scan_limit")
            .eq("user_id", user.id)
            .single();

        if (userError || !userData) {
            console.error("User plan error:", userError?.message ?? "No user plan found");
            throw new Error("Could not fetch user plan");
        }

        const dailyLimit: number | null = userData.daily_scan_limit;

        const now = new Date();

        const { data: usage, error: usageError } = await getUserTierNLimit
            .from("ai_usage")
            .select("*")
            .eq("user_id", user.id)
            .single();

        if (usageError && usageError.code !== "PGRST116") {
            console.error("Usage fetch error:", usageError.message);
            throw usageError;
        }

        if (!usage) {
            await getUserTierNLimit.from("ai_usage").insert({
                user_id: user.id,
                scan_count: 1,
                last_reset: now.toISOString(),
            });
        } else {
            const lastReset = new Date(usage.last_reset);
            const NewDay =
                now.getUTCFullYear() !== lastReset.getUTCFullYear() ||
                now.getUTCMonth() !== lastReset.getUTCMonth() ||
                now.getUTCDate() !== lastReset.getUTCDate();

            if (NewDay) {
                await getUserTierNLimit
                    .from("ai_usage")
                    .update({ scan_count: 1, last_reset: now.toISOString() })
                    .eq("user_id", user.id);
            } else if (dailyLimit !== null && usage.scan_count >= dailyLimit) {
                return new Response(
                    JSON.stringify({
                        error: "Daily scan limit reached",
                        tier: userData.tier,
                        limit: dailyLimit,
                        message: `You have reached your ${dailyLimit} receipt scans for today. Try again tomorrow or upgrade your plan.`,
                    }),
                    {
                        status: 429,
                        headers: { ...corsHeaders, "Content-Type": "application/json" },
                    }
                );
            } else {
                await getUserTierNLimit
                    .from("ai_usage")
                    .update({ scan_count: usage.scan_count + 1 })
                    .eq("user_id", user.id);
            }
        }

        const { ocrText } = await req.json();
        if (!ocrText) {
            return new Response(JSON.stringify({ error: "Missing ocrText" }), {
                status: 400,
                headers: { ...corsHeaders, "Content-Type": "application/json" },
            });
        }

        const result = await selectModel(ocrText)

        const rawText = result.response.text();
        const parsed = JSON.parse(rawText.replace(/```json|```/g, "").trim());

        if (!parsed || typeof parsed !== "object") {
            console.error("Gemini error: Invalid response structure", rawText);
            throw new Error("Invalid response structure from Gemini");
        }

        const currentCount = usage ? usage.scan_count + 1 : 1;
        const scansRemaining = dailyLimit === null
            ? null
            : Math.max(0, dailyLimit - currentCount);

        return new Response(
            JSON.stringify({
                success: true,
                receipt: {
                    merchant_name: parsed.merchant_name ?? null,
                    address: parsed.address ?? null,
                    date: parsed.date ?? null,
                    receipt_items: parsed.receipt_items ?? [],
                    sub_total: parsed.sub_total ?? null,
                    tax: parsed.tax ?? null,
                    discounts: parsed.discounts ?? [],
                    total: parsed.total ?? null,
                },
                usage: {
                    tier: userData.tier,
                    scansUsedToday: currentCount,
                    scansRemaining: scansRemaining,
                    dailyLimit: dailyLimit,
                },
            }),
            {
                status: 200,
                headers: { ...corsHeaders, "Content-Type": "application/json" },
            }
        );

    } catch (err) {
        console.error("Unexpected error:", String(err));
        return new Response(JSON.stringify({ error: "Unexpected error", detail: String(err) }), {
            status: 500,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
    }
});


async function selectModel(ocrText: string) {

    try {
        const result = await model.generateContent("splitbill", { ocrText });
        return result;
        
    } catch (err) {
        const msg = String(err).toLowerCase();
        const isOverloaded =
          msg.includes("overloaded") ||
          msg.includes("500") ||
          msg.includes("resource exhausted") ||
          msg.includes("429") ||
          msg.includes("high demand");

        if (isOverloaded) {
            console.warn("Primary model overloaded, falling back to splitbill-fallback template");
            const fallbackResult = await model.generateContent("splitbill-fallback", { ocrText });
            return fallbackResult;
        }
        throw err;
      }
}
