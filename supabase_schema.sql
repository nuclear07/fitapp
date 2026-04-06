-- Create the users table
CREATE TABLE IF NOT EXISTS public.users (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  name TEXT,
  email TEXT NOT NULL,
  profile_image TEXT,
  age INTEGER,
  gender TEXT,
  height REAL,
  weight REAL,
  fitness_goal TEXT,
  activity_level TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ,
  is_premium BOOLEAN DEFAULT false,
  streak_count INTEGER DEFAULT 0,
  achievements TEXT[] DEFAULT '{}'::TEXT[]
);

-- Enable Row Level Security (RLS)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Create policies so users can only view and edit their own profiles
CREATE POLICY "Users can view their own profile" 
ON public.users FOR SELECT 
TO authenticated 
USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile" 
ON public.users FOR INSERT 
TO authenticated 
WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own profile" 
ON public.users FOR UPDATE 
TO authenticated 
USING (auth.uid() = id) 
WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can delete their own profile" 
ON public.users FOR DELETE 
TO authenticated 
USING (auth.uid() = id);
