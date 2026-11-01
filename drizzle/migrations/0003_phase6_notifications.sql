REVOKE INSERT, UPDATE, DELETE ON public.notifications FROM authenticated, anon;
GRANT UPDATE (read) ON public.notifications TO authenticated;

CREATE OR REPLACE FUNCTION public.notify_exchange_change()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE sname text; rname text; pname text;
BEGIN
  SELECT name INTO sname FROM skills WHERE id = NEW.skill_id;
  SELECT coalesce(nullif(full_name,''),'A member') INTO rname FROM profiles WHERE id = NEW.requester_id;
  SELECT coalesce(nullif(full_name,''),'A member') INTO pname FROM profiles WHERE id = NEW.provider_id;
  IF TG_OP = 'INSERT' THEN
    INSERT INTO notifications (user_id, title, message, link)
    VALUES (NEW.provider_id, 'New exchange request', rname || ' wants to learn ' || coalesce(sname,'a skill') || ' from you.', '/requests');
  ELSIF NEW.status <> OLD.status THEN
    IF NEW.status IN ('accepted','declined') THEN
      INSERT INTO notifications (user_id, title, message, link)
      VALUES (NEW.requester_id, 'Request ' || NEW.status, pname || ' ' || NEW.status || ' your request for ' || coalesce(sname,'a skill') || '.', '/requests');
    ELSIF NEW.status = 'cancelled' THEN
      INSERT INTO notifications (user_id, title, message, link)
      VALUES (NEW.provider_id, 'Request cancelled', rname || ' cancelled the request for ' || coalesce(sname,'a skill') || '.', '/requests');
    ELSIF NEW.status = 'completed' THEN
      INSERT INTO notifications (user_id, title, message, link)
      VALUES (NEW.provider_id, 'Session completed', rname || ' completed the ' || coalesce(sname,'') || ' session and left you a review.', '/wallet');
    END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER exchange_requests_notify AFTER INSERT OR UPDATE ON public.exchange_requests
  FOR EACH ROW EXECUTE FUNCTION public.notify_exchange_change();