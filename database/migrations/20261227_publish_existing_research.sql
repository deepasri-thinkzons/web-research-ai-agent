-- One-time product request: expose reports that already existed when Explore launched.
-- The column default remains false, so all new research stays private.
update public.research_history
set is_public = true
where is_public is distinct from true;
