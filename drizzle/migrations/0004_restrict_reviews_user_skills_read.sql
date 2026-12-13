DROP POLICY IF EXISTS "Authenticated users view reviews" ON public.reviews;
CREATE POLICY "Participants view reviews" ON public.reviews FOR SELECT TO authenticated
USING ((select auth.uid()) = reviewer_id OR (select auth.uid()) = reviewee_id);
DROP POLICY IF EXISTS "Public user_skills read" ON public.user_skills;
CREATE POLICY "Signed-in users read user_skills" ON public.user_skills FOR SELECT TO authenticated
USING ((select auth.uid()) IS NOT NULL);