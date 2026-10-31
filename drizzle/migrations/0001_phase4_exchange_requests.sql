CREATE TABLE public.exchange_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  requester_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  provider_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  skill_id uuid NOT NULL REFERENCES public.skills(id),
  offered_skill_id uuid REFERENCES public.skills(id),
  exchange_type text NOT NULL DEFAULT 'credit' CHECK (exchange_type IN ('reciprocal','credit')),
  message text CHECK (char_length(message) <= 500),
  proposed_at timestamptz,
  duration_minutes integer NOT NULL DEFAULT 60 CHECK (duration_minutes BETWEEN 15 AND 240),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','accepted','declined','cancelled','completed')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON public.exchange_requests(requester_id);
CREATE INDEX ON public.exchange_requests(provider_id);

GRANT SELECT, INSERT, UPDATE ON public.exchange_requests TO authenticated;
GRANT ALL ON public.exchange_requests TO service_role;
ALTER TABLE public.exchange_requests ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Participants view requests" ON public.exchange_requests FOR SELECT TO authenticated
  USING (auth.uid() = requester_id OR auth.uid() = provider_id);
CREATE POLICY "Users create own requests" ON public.exchange_requests FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = requester_id AND status = 'pending');
CREATE POLICY "Participants update requests" ON public.exchange_requests FOR UPDATE TO authenticated
  USING (auth.uid() = requester_id OR auth.uid() = provider_id)
  WITH CHECK (auth.uid() = requester_id OR auth.uid() = provider_id);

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
  -- UPDATE: only status may change, via allowed transitions
  IF NEW.requester_id <> OLD.requester_id OR NEW.provider_id <> OLD.provider_id OR NEW.skill_id <> OLD.skill_id
     OR NEW.offered_skill_id IS DISTINCT FROM OLD.offered_skill_id OR NEW.exchange_type <> OLD.exchange_type
     OR NEW.message IS DISTINCT FROM OLD.message OR NEW.proposed_at IS DISTINCT FROM OLD.proposed_at
     OR NEW.duration_minutes <> OLD.duration_minutes OR NEW.created_at <> OLD.created_at THEN
    RAISE EXCEPTION 'Only the request status can be changed';
  END IF;
  IF uid IS NOT NULL AND NEW.status <> OLD.status THEN
    IF OLD.status = 'pending' AND NEW.status IN ('accepted','declined') AND uid = OLD.provider_id THEN NULL;
    ELSIF OLD.status IN ('pending','accepted') AND NEW.status = 'cancelled' AND uid = OLD.requester_id THEN NULL;
    ELSE RAISE EXCEPTION 'Status change from % to % is not allowed', OLD.status, NEW.status;
    END IF;
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END $$;

CREATE TRIGGER exchange_requests_validate BEFORE INSERT OR UPDATE ON public.exchange_requests
  FOR EACH ROW EXECUTE FUNCTION public.validate_exchange_request();

CREATE POLICY "View exchange partner profiles" ON public.profiles FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.exchange_requests r
    WHERE (r.requester_id = auth.uid() AND r.provider_id = profiles.id)
       OR (r.provider_id = auth.uid() AND r.requester_id = profiles.id)));