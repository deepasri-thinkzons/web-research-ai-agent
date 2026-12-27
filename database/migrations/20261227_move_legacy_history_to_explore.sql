-- Treat every report present at cutover as unowned community history.
-- New research inserts keep the authenticated user_id and the is_public default false.
update public.research_history
set user_id = null,
    is_public = true;
