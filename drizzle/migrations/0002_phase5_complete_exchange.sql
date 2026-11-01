CREATE OR REPLACE FUNCTION public.validate_exchange_request()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE uid uuid := auth.uid();
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.requester_id = NEW.provider_id THEN RAISE EXCEPTION 'You cannot request an exchange with yourself'; END IF;
    IF NOT EXISTS (SELECT 1 FROM user_skills WHERE user_id = NEW.provider_id AND skill_id = NEW.skill_id AND type = 'teach') THEN
      RAISE EXCEPTION 'This member does not teach that skill';
    END IF;
    IF NEW.proposed_at IS NOT NULL AND NEW.proposed_at < now() THEN RAISE EXCEPTION 'Proposed time must be in the future'; END IF;
    IF NEW.exchange_type = 'credit' AND (SELECT to_credits FROM profiles WHERE id = NEW.requester_id) < 1 THEN
      RAISE EXCEPTION 'You need at least 1 TO Credit for a credit exchange';
    END IF;
    IF NEW.exchange_type = 'reciprocal' AND NEW.offered_skill_id IS NULL THEN
      RAISE EXCEPTION 'Reciprocal exchanges need a skill you offer in return';
    END IF;
    IF EXISTS (SELECT 1 FROM exchange_requests WHERE requester_id = NEW.requester_id AND provider_id = NEW.provider_id
               AND skill_id = NEW.skill_id AND status IN ('pending','accepted')) THEN
      RAISE EXCEPTION 'You already have an open request for this skill with this member';
    END IF;
    RETURN NEW;
  END IF;
  IF NEW.requester_id <> OLD.requester_id OR NEW.provider_id <> OLD.provider_id OR NEW.skill_id <> OLD.skill_id
     OR NEW.offered_skill_id IS DISTINCT FROM OLD.offered_skill_id OR NEW.exchange_type <> OLD.exchange_type
     OR NEW.message IS DISTINCT FROM OLD.message OR NEW.proposed_at IS DISTINCT FROM OLD.proposed_at
     OR NEW.duration_minutes <> OLD.duration_minutes OR NEW.created_at <> OLD.created_at THEN
    RAISE EXCEPTION 'Only the request status can be changed';
  END IF;
  IF uid IS NOT NULL AND NEW.status <> OLD.status THEN
    IF OLD.status = 'pending' AND NEW.status IN ('accepted','declined') AND uid = OLD.provider_id THEN NULL;
    ELSIF OLD.status IN ('pending','accepted') AND NEW.status = 'cancelled' AND uid = OLD.requester_id THEN NULL;
    ELSIF OLD.status = 'accepted' AND NEW.status = 'completed'
          AND coalesce(current_setting('tradeoff.completing', true), '') = 'on' THEN NULL;
    ELSE RAISE EXCEPTION 'Status change from % to % is not allowed', OLD.status, NEW.status;
    END IF;
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END $$;

CREATE UNIQUE INDEX IF NOT EXISTS reviews_one_per_request_reviewer ON public.reviews (request_id, reviewer_id);
CREATE UNIQUE INDEX IF NOT EXISTS credit_tx_one_per_request_user ON public.credit_transactions (reference_id, user_id, transaction_type) WHERE reference_id IS NOT NULL;

REVOKE INSERT, UPDATE, DELETE ON public.credit_transactions FROM authenticated, anon;
REVOKE INSERT, UPDATE, DELETE ON public.reviews FROM authenticated, anon;
DROP POLICY IF EXISTS "Users insert reviews" ON public.reviews;

CREATE OR REPLACE FUNCTION public.complete_exchange(_request_id uuid, _rating integer, _comment text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE uid uuid := auth.uid(); r exchange_requests%ROWTYPE; bal integer;
BEGIN
  IF uid IS NULL THEN RAISE EXCEPTION 'Not signed in'; END IF;
  IF _rating IS NULL OR _rating < 1 OR _rating > 5 THEN RAISE EXCEPTION 'Rating must be between 1 and 5'; END IF;
  SELECT * INTO r FROM exchange_requests WHERE id = _request_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Request not found'; END IF;
  IF r.requester_id <> uid THEN RAISE EXCEPTION 'Only the learner can complete this session'; END IF;
  IF r.status = 'completed' THEN RAISE EXCEPTION 'This session is already completed'; END IF;
  IF r.status <> 'accepted' THEN RAISE EXCEPTION 'Only accepted sessions can be completed'; END IF;
  IF r.provider_id = uid THEN RAISE EXCEPTION 'You cannot review yourself'; END IF;

  IF r.exchange_type = 'credit' THEN
    SELECT to_credits INTO bal FROM profiles WHERE id = r.requester_id FOR UPDATE;
    IF bal < 1 THEN RAISE EXCEPTION 'Not enough TO Credits to complete this session'; END IF;
    PERFORM 1 FROM profiles WHERE id = r.provider_id FOR UPDATE;
    UPDATE profiles SET to_credits = to_credits - 1 WHERE id = r.requester_id;
    UPDATE profiles SET to_credits = to_credits + 1 WHERE id = r.provider_id;
    INSERT INTO credit_transactions (user_id, amount, transaction_type, reference_id, description) VALUES
      (r.requester_id, -1, 'session_spent', r.id, 'Paid 1 TO Credit for a learning session'),
      (r.provider_id, 1, 'session_earned', r.id, 'Earned 1 TO Credit for teaching a session');
  END IF;

  INSERT INTO reviews (request_id, reviewer_id, reviewee_id, rating, comment)
  VALUES (r.id, uid, r.provider_id, _rating, nullif(trim(coalesce(_comment, '')), ''));

  UPDATE profiles p SET rating_count = s.c, rating_avg = s.a
  FROM (SELECT count(*)::int c, round(avg(rating)::numeric, 2) a FROM reviews WHERE reviewee_id = r.provider_id) s
  WHERE p.id = r.provider_id;

  PERFORM set_config('tradeoff.completing', 'on', true);
  UPDATE exchange_requests SET status = 'completed' WHERE id = r.id;
  PERFORM set_config('tradeoff.completing', 'off', true);
END $$;

REVOKE EXECUTE ON FUNCTION public.complete_exchange(uuid, integer, text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.complete_exchange(uuid, integer, text) TO authenticated;