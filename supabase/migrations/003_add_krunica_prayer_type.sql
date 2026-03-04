-- Add 'krunica' to prayer_completions.prayer_type CHECK constraint
ALTER TABLE prayer_completions
  DROP CONSTRAINT IF EXISTS prayer_completions_prayer_type_check;

ALTER TABLE prayer_completions
  ADD CONSTRAINT prayer_completions_prayer_type_check
  CHECK (prayer_type IN ('saint', 'intention', 'daily', 'loth', 'krunica'));
