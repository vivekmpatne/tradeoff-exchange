import { supabase } from "@/integrations/supabase/client";

export type MasterSkill = {
  id: string;
  name: string;
  category: string;
  description: string | null;
};

export type UserSkill = {
  id: string;
  user_id: string;
  skill_id: string;
  type: "teach" | "learn";
  proficiency: "beginner" | "intermediate" | "advanced";
  description: string | null;
  skills: MasterSkill;
};

export async function fetchMasterSkills(): Promise<MasterSkill[]> {
  const { data, error } = await supabase
    .from("skills")
    .select("*")
    .order("name", { ascending: true });
  if (error) throw error;
  return (data as unknown as MasterSkill[]) || [];
}

export async function fetchUserSkills(userId: string): Promise<UserSkill[]> {
  const { data, error } = await supabase
    .from("user_skills")
    .select("*, skills:skill_id(*)")
    .eq("user_id", userId);
  if (error) throw error;
  return (data as unknown as UserSkill[]) || [];
}

export async function addUserSkill(params: {
  userId: string;
  skillId: string;
  type: "teach" | "learn";
  proficiency: "beginner" | "intermediate" | "advanced";
  description?: string;
}) {
  const { error } = await supabase.from("user_skills").insert({
    user_id: params.userId,
    skill_id: params.skillId,
    type: params.type,
    proficiency: params.proficiency,
    description: params.description || null,
  });
  if (error) throw error;
}

export async function removeUserSkill(userSkillId: string) {
  const { error } = await supabase.from("user_skills").delete().eq("id", userSkillId);
  if (error) throw error;
}
