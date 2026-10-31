import { Link, useNavigate } from "@tanstack/react-router";
import { useQueryClient } from "@tanstack/react-query";
import { Coins, Inbox, LayoutDashboard, LogOut, User as UserIcon, Sparkles } from "lucide-react";
import { Logo } from "@/components/brand/Logo";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { Skeleton } from "@/components/ui/skeleton";
import { supabase } from "@/integrations/supabase/client";
import { useAuth, useProfile } from "@/lib/auth";

function initials(name: string, email: string) {
  const src = name.trim() || email;
  return src.split(/\s+/).map((p) => p[0]).join("").slice(0, 2).toUpperCase();
}

export function AppHeader() {
  const { user } = useAuth();
  const { data: profile, isLoading } = useProfile();
  const queryClient = useQueryClient();
  const navigate = useNavigate();

  async function signOut() {
    await queryClient.cancelQueries();
    queryClient.clear();
    await supabase.auth.signOut();
    navigate({ to: "/login", replace: true });
  }

  const name = profile?.full_name || user?.email || "";

  return (
    <header className="sticky top-0 z-40 border-b border-border bg-card/90 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4 sm:px-6">
        <div className="flex items-center gap-6">
          <Logo to="/dashboard" />
          <nav className="hidden items-center gap-1 sm:flex">
            <Link
              to="/dashboard"
              className="rounded-lg px-3 py-1.5 text-sm font-medium text-muted-foreground hover:bg-secondary hover:text-foreground transition"
              activeProps={{ className: "bg-secondary text-foreground font-semibold" }}
            >
              Dashboard
            </Link>
            <Link
              to="/matches"
              className="inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-sm font-medium text-muted-foreground hover:bg-secondary hover:text-foreground transition"
              activeProps={{ className: "bg-secondary text-foreground font-semibold" }}
            >
              <Sparkles className="h-3.5 w-3.5 text-primary" />
              Find Matches
            </Link>
            <Link
              to="/requests"
              className="rounded-lg px-3 py-1.5 text-sm font-medium text-muted-foreground hover:bg-secondary hover:text-foreground transition"
              activeProps={{ className: "bg-secondary text-foreground font-semibold" }}
            >
              Requests
            </Link>
            <Link
              to="/profile"
              className="rounded-lg px-3 py-1.5 text-sm font-medium text-muted-foreground hover:bg-secondary hover:text-foreground transition"
              activeProps={{ className: "bg-secondary text-foreground font-semibold" }}
            >
              My Skills
            </Link>
          </nav>
        </div>

        <div className="flex items-center gap-3">
          {isLoading ? (
            <Skeleton className="h-8 w-20 rounded-full" />
          ) : (
            <span
              className="inline-flex items-center gap-1.5 rounded-full bg-primary-soft px-3 py-1.5 text-sm font-semibold text-accent-foreground"
              title="Your TO Credits"
            >
              <Coins className="h-4 w-4" />
              {profile?.to_credits ?? 0}
              <span className="hidden font-medium sm:inline">TO</span>
            </span>
          )}
          <DropdownMenu>
            <DropdownMenuTrigger
              className="rounded-full outline-none ring-offset-2 focus-visible:ring-2 focus-visible:ring-ring"
              aria-label="Account menu"
            >
              <Avatar className="h-9 w-9 border border-border">
                {profile?.avatar_url ? <AvatarImage src={profile.avatar_url} alt={name} /> : null}
                <AvatarFallback className="bg-secondary text-sm font-semibold">
                  {initials(profile?.full_name ?? "", user?.email ?? "?")}
                </AvatarFallback>
              </Avatar>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end" className="w-56">
              <DropdownMenuLabel className="space-y-0.5">
                <p className="truncate text-sm font-semibold">{profile?.full_name || "Your account"}</p>
                <p className="truncate text-xs font-normal text-muted-foreground">{user?.email}</p>
              </DropdownMenuLabel>
              <DropdownMenuSeparator />
              <DropdownMenuItem asChild>
                <Link to="/dashboard">
                  <LayoutDashboard className="mr-2 h-4 w-4" />
                  Dashboard
                </Link>
              </DropdownMenuItem>
              <DropdownMenuItem asChild>
                <Link to="/matches">
                  <Sparkles className="mr-2 h-4 w-4 text-primary" />
                  Find Matches
                </Link>
              </DropdownMenuItem>
              <DropdownMenuItem asChild>
                <Link to="/requests">
                  <Inbox className="mr-2 h-4 w-4" />
                  Requests
                </Link>
              </DropdownMenuItem>
              <DropdownMenuItem asChild>
                <Link to="/profile">
                  <UserIcon className="mr-2 h-4 w-4" />
                  Profile & Skills
                </Link>
              </DropdownMenuItem>
              <DropdownMenuSeparator />
              <DropdownMenuItem onSelect={signOut} className="text-destructive focus:text-destructive">
                <LogOut className="mr-2 h-4 w-4" />
                Sign out
              </DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </div>
      </div>
    </header>
  );
}
