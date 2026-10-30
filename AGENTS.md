<!-- LOVABLE:BEGIN -->
> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.
<!-- LOVABLE:END -->

## Architecture rules
- Auth: Lovable Cloud email/password; signed-in pages live under `src/routes/_authenticated/` (client-only gate redirects to /login). Why: session is in localStorage.
- Profiles are created by a DB trigger on signup; credits/ratings/email are protected from client updates by a trigger. Why: wallet integrity.
- Roles live only in `public.user_roles` checked via `has_role()`. Why: prevents privilege escalation.
