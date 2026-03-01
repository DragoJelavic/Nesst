-- Nesst Initial Schema
-- Tables: couples, profiles, tasks, saints, prayers, prayer_completions
-- + RLS policies, RPC functions, triggers, indexes, realtime

-- ============================================================
-- 1. EXTENSIONS
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- 2. TABLES
-- ============================================================

-- Couples (created first, referenced by profiles)
CREATE TABLE IF NOT EXISTS public.couples (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  invite_code TEXT UNIQUE NOT NULL,
  partner1_id UUID,
  partner2_id UUID,
  created_at TIMESTAMPTZ DEFAULT now(),
  CONSTRAINT fk_partner1 FOREIGN KEY (partner1_id) REFERENCES auth.users(id),
  CONSTRAINT fk_partner2 FOREIGN KEY (partner2_id) REFERENCES auth.users(id)
);

-- Profiles
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  name TEXT NOT NULL DEFAULT '',
  avatar_url TEXT,
  gender TEXT CHECK (gender IN ('M', 'F')),
  couple_id UUID REFERENCES public.couples(id),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Tasks
CREATE TABLE IF NOT EXISTS public.tasks (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  couple_id UUID REFERENCES public.couples(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  assigned_to UUID REFERENCES auth.users(id),
  created_by UUID REFERENCES auth.users(id) NOT NULL,
  due_date DATE,
  priority TEXT DEFAULT 'medium' CHECK (priority IN ('low','medium','high')),
  category TEXT DEFAULT 'general',
  is_completed BOOLEAN DEFAULT false,
  completed_at TIMESTAMPTZ,
  completed_by UUID REFERENCES auth.users(id),
  is_recurring BOOLEAN DEFAULT false,
  recurrence_rule TEXT,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Saints
CREATE TABLE IF NOT EXISTS public.saints (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  feast_month INT NOT NULL CHECK (feast_month BETWEEN 1 AND 12),
  feast_day INT NOT NULL CHECK (feast_day BETWEEN 1 AND 31),
  biography TEXT NOT NULL,
  patronage TEXT,
  prayer TEXT NOT NULL,
  image_url TEXT,
  liturgical_color TEXT DEFAULT 'white',
  UNIQUE(feast_month, feast_day)
);

-- Prayers
CREATE TABLE IF NOT EXISTS public.prayers (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  category TEXT NOT NULL,
  intention_tags TEXT[] DEFAULT '{}',
  source TEXT,
  saint_id UUID REFERENCES public.saints(id),
  is_traditional BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Prayer completions
CREATE TABLE IF NOT EXISTS public.prayer_completions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  couple_id UUID REFERENCES public.couples(id) NOT NULL,
  prayer_type TEXT NOT NULL CHECK (prayer_type IN ('saint','intention','daily','loth')),
  prayer_ref TEXT,
  completed_at TIMESTAMPTZ DEFAULT now()
);

-- Immutable date cast function for index
CREATE OR REPLACE FUNCTION public.to_date_immutable(ts TIMESTAMPTZ)
RETURNS DATE AS $$
  SELECT ts::date;
$$ LANGUAGE sql IMMUTABLE;

-- Unique constraint for one prayer type per user per day
CREATE UNIQUE INDEX IF NOT EXISTS idx_prayer_completions_unique_day
  ON public.prayer_completions (user_id, prayer_type, public.to_date_immutable(completed_at));

-- ============================================================
-- 3. INDEXES
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_tasks_couple ON public.tasks(couple_id);
CREATE INDEX IF NOT EXISTS idx_tasks_assigned ON public.tasks(assigned_to);
CREATE INDEX IF NOT EXISTS idx_tasks_due ON public.tasks(due_date);
CREATE INDEX IF NOT EXISTS idx_saints_feast ON public.saints(feast_month, feast_day);
CREATE INDEX IF NOT EXISTS idx_prayers_category ON public.prayers(category);
CREATE INDEX IF NOT EXISTS idx_prayers_tags ON public.prayers USING gin(intention_tags);
CREATE INDEX IF NOT EXISTS idx_prayer_completions_user ON public.prayer_completions(user_id, completed_at);

-- ============================================================
-- 4. TRIGGER: Auto-create profile on signup
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'full_name', ''));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================
-- 5. REALTIME
-- ============================================================
ALTER PUBLICATION supabase_realtime ADD TABLE public.tasks;
ALTER PUBLICATION supabase_realtime ADD TABLE public.prayer_completions;

-- ============================================================
-- 6. ROW LEVEL SECURITY
-- ============================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.couples ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saints ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayer_completions ENABLE ROW LEVEL SECURITY;

-- Profiles: users can read/update own + partner's profile
CREATE POLICY "Users can view own profile" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can view partner profile" ON public.profiles
  FOR SELECT USING (
    couple_id IN (
      SELECT couple_id FROM public.profiles WHERE id = auth.uid()
    )
  );

CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Couples: members can view/create/update
CREATE POLICY "Couple members can view" ON public.couples
  FOR SELECT USING (
    partner1_id = auth.uid() OR partner2_id = auth.uid()
  );

CREATE POLICY "Anyone can create a couple" ON public.couples
  FOR INSERT WITH CHECK (partner1_id = auth.uid());

CREATE POLICY "Members can update couple" ON public.couples
  FOR UPDATE USING (
    partner1_id = auth.uid() OR partner2_id = auth.uid()
  );

-- Tasks: couple members can CRUD
CREATE POLICY "Couple members can view tasks" ON public.tasks
  FOR SELECT USING (
    couple_id IN (
      SELECT couple_id FROM public.profiles WHERE id = auth.uid()
    )
  );

CREATE POLICY "Couple members can create tasks" ON public.tasks
  FOR INSERT WITH CHECK (
    couple_id IN (
      SELECT couple_id FROM public.profiles WHERE id = auth.uid()
    ) AND created_by = auth.uid()
  );

CREATE POLICY "Couple members can update tasks" ON public.tasks
  FOR UPDATE USING (
    couple_id IN (
      SELECT couple_id FROM public.profiles WHERE id = auth.uid()
    )
  );

CREATE POLICY "Couple members can delete tasks" ON public.tasks
  FOR DELETE USING (
    couple_id IN (
      SELECT couple_id FROM public.profiles WHERE id = auth.uid()
    )
  );

-- Saints + Prayers: public content
CREATE POLICY "Saints are public" ON public.saints
  FOR SELECT USING (true);

CREATE POLICY "Prayers are public" ON public.prayers
  FOR SELECT USING (true);

-- Prayer completions: users can view couple's + insert own
CREATE POLICY "Users can view own completions" ON public.prayer_completions
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can view partner completions" ON public.prayer_completions
  FOR SELECT USING (
    couple_id IN (
      SELECT couple_id FROM public.profiles WHERE id = auth.uid()
    )
  );

CREATE POLICY "Users can insert own completions" ON public.prayer_completions
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ============================================================
-- 7. RPC FUNCTIONS
-- ============================================================

-- Join couple atomically (SECURITY DEFINER bypasses RLS)
CREATE OR REPLACE FUNCTION join_couple(p_invite_code TEXT, p_user_id UUID)
RETURNS UUID AS $$
DECLARE
  v_couple_id UUID;
BEGIN
  UPDATE couples SET partner2_id = p_user_id
  WHERE invite_code = p_invite_code AND partner2_id IS NULL
  RETURNING id INTO v_couple_id;

  IF v_couple_id IS NULL THEN
    RAISE EXCEPTION 'Invalid or already used invite code';
  END IF;

  UPDATE profiles SET couple_id = v_couple_id WHERE id = p_user_id;
  RETURN v_couple_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Prayer streak (consecutive days)
CREATE OR REPLACE FUNCTION get_prayer_streak(p_user_id UUID)
RETURNS INT AS $$
DECLARE
  streak INT := 0;
  check_date DATE := CURRENT_DATE;
  has_prayer BOOLEAN;
BEGIN
  LOOP
    SELECT EXISTS(
      SELECT 1 FROM prayer_completions
      WHERE user_id = p_user_id AND completed_at::date = check_date
    ) INTO has_prayer;

    IF has_prayer THEN
      streak := streak + 1;
      check_date := check_date - INTERVAL '1 day';
    ELSE
      EXIT;
    END IF;
  END LOOP;
  RETURN streak;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Couple prayer days this week (days both partners prayed)
CREATE OR REPLACE FUNCTION get_couple_prayer_days_this_week(p_couple_id UUID)
RETURNS INT AS $$
DECLARE
  week_start DATE := date_trunc('week', CURRENT_DATE)::date;
BEGIN
  RETURN (
    SELECT COUNT(DISTINCT d)
    FROM generate_series(week_start, CURRENT_DATE, '1 day'::interval) AS d
    WHERE EXISTS (
      SELECT 1 FROM prayer_completions pc
      JOIN profiles p ON pc.user_id = p.id
      WHERE p.couple_id = p_couple_id
        AND pc.completed_at::date = d::date
      GROUP BY d::date
      HAVING COUNT(DISTINCT pc.user_id) = 2
    )
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
