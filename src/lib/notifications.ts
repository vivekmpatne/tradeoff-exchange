import { supabase } from "@/integrations/supabase/client";

export interface NotificationItem {
  id: string;
  user_id: string;
  title: string;
  message: string;
  link: string | null;
  read: boolean;
  created_at: string;
}

export async function fetchMyNotifications(): Promise<NotificationItem[]> {
  const { data, error } = await supabase
    .from("notifications" as any)
    .select("*")
    .order("created_at", { ascending: false })
    .limit(10);
  if (error) {
    console.error("Error fetching notifications:", error);
    return [];
  }
  return data as unknown as NotificationItem[];
}

export async function markNotificationAsRead(id: string) {
  await supabase.from("notifications" as any).update({ read: true }).eq("id", id);
}
