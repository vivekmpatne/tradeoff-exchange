import { supabase } from "@/integrations/supabase/client";

export interface CreditTransaction {
  id: string;
  user_id: string;
  amount: number;
  transaction_type: "welcome_bonus" | "session_earned" | "session_spent" | "refund";
  reference_id: string | null;
  description: string;
  created_at: string;
}

export interface Review {
  id: string;
  request_id: string;
  reviewer_id: string;
  reviewee_id: string;
  rating: number;
  comment: string | null;
  created_at: string;
  reviewer?: { full_name: string; avatar_url: string | null } | null;
}

export async function fetchMyTransactions(): Promise<CreditTransaction[]> {
  const { data, error } = await supabase
    .from("credit_transactions" as any)
    .select("*")
    .order("created_at", { ascending: false });
  if (error) {
    console.error("Error fetching transactions:", error);
    return [];
  }
  return data as unknown as CreditTransaction[];
}

export async function submitReviewAndComplete(params: {
  requestId: string;
  revieweeId: string;
  rating: number;
  comment: string;
  isCreditExchange: boolean;
  providerId: string;
  requesterId: string;
}) {
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) throw new Error("Not signed in");

  // 1. Insert review
  const { error: reviewErr } = await supabase.from("reviews" as any).insert({
    request_id: params.requestId,
    reviewer_id: user.id,
    reviewee_id: params.revieweeId,
    rating: params.rating,
    comment: params.comment.trim() || null,
  });
  if (reviewErr) throw reviewErr;

  // 2. Mark request completed
  const { error: reqErr } = await supabase
    .from("exchange_requests")
    .update({ status: "completed" })
    .eq("id", params.requestId);
  if (reqErr) throw reqErr;

  // 3. If credit exchange, log ledger entry
  if (params.isCreditExchange) {
    await supabase.from("credit_transactions" as any).insert([
      {
        user_id: params.providerId,
        amount: 1,
        transaction_type: "session_earned",
        reference_id: params.requestId,
        description: "Earned 1 TO Credit for skill teaching session",
      },
      {
        user_id: params.requesterId,
        amount: -1,
        transaction_type: "session_spent",
        reference_id: params.requestId,
        description: "Paid 1 TO Credit for skill learning session",
      },
    ]);
  }
}
