import type { ReactNode } from "react";
import { createFileRoute } from "@tanstack/react-router";
import { Coins, GraduationCap, Sparkles, Star } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { useProfile } from "@/lib/auth";

export const Route = createFileRoute("/_authenticated/dashboard")({
  head: () => ({
    meta: [
      { title: "Dashboard — TRADEOFF" },
      { name: "description", content: "Your TRADEOFF dashboard." },
      { property: "og:title", content: "Dashboard — TRADEOFF" },
      { property: "og:description", content: "Your TRADEOFF dashboard." },
    ],
  }),
  component: Dashboard,
});

function Dashboard() {
  const { data: profile, isLoading, error } = useProfile();

  if (error) {
    return <p className="mx-auto max-w-6xl px-6 py-10 text-destructive">Couldn't load your profile. Please refresh.</p>;
  }

  const first = profile?.full_name?.split(" ")[0];

  return (
    <main className="mx-auto max-w-6xl space-y-8 px-4 py-10 sm:px-6">
      <div>
        {isLoading ? <Skeleton className="h-9 w-64" /> : (
          <h1 className="text-3xl font-extrabold text-foreground">Hi{first ? `, ${first}` : ""} 👋</h1>
        )}
        <p className="mt-1 text-muted-foreground">Here's where your skill exchanges will live.</p>
      </div>

      <div className="grid gap-4 sm:grid-cols-3">
        <Stat icon={<Coins className="h-5 w-5" />} label="TO Credits" value={profile?.to_credits} loading={isLoading} accent />
        <Stat icon={<Star className="h-5 w-5" />} label="Rating" value={profile ? (profile.rating_count ? Number(profile.rating_avg).toFixed(1) : "—") : undefined} hint={profile ? `${profile.rating_count} reviews` : ""} loading={isLoading} />
        <Stat icon={<GraduationCap className="h-5 w-5" />} label="Sessions" value={0} hint="None yet" loading={isLoading} />
      </div>

      <section className="flex flex-col items-start gap-4 rounded-2xl border border-dashed border-border bg-card p-8 shadow-[var(--shadow-soft)] sm:flex-row sm:items-center">
        <span className="grid h-12 w-12 place-items-center rounded-xl bg-primary-soft text-primary"><Sparkles className="h-6 w-6" /></span>
        <div className="flex-1">
          <h2 className="text-lg font-bold">Profile setup is coming next</h2>
          <p className="text-sm text-muted-foreground">Soon you'll add skills you teach and want to learn, and we'll find your matches.</p>
        </div>
      </section>
    </main>
  );
}

function Stat({ icon, label, value, hint, loading, accent }: {
  icon: ReactNode; label: string; value?: number | string | undefined; hint?: string | undefined; loading: boolean; accent?: boolean;
}) {
  return (
    <div className="rounded-2xl border border-border bg-card p-5 shadow-[var(--shadow-soft)]">
      <div className={`mb-4 grid h-10 w-10 place-items-center rounded-lg ${accent ? "bg-primary text-primary-foreground" : "bg-secondary text-foreground"}`}>{icon}</div>
      <p className="text-sm text-muted-foreground">{label}</p>
      {loading ? <Skeleton className="mt-1 h-8 w-16" /> : <p className="font-display text-3xl font-extrabold">{value ?? "—"}</p>}
      {hint && !loading && <p className="text-xs text-muted-foreground">{hint}</p>}
    </div>
  );
}
