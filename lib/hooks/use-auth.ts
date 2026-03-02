"use client";

import { useEffect, useState, useCallback } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { createClient } from "@/lib/supabase/client";
import { mapAuthError } from "@/lib/utils/auth-errors";
import type { Profile } from "@/lib/types";
import type { User } from "@supabase/supabase-js";

export function useAuth() {
  const supabase = createClient();
  const queryClient = useQueryClient();
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    supabase.auth.getUser().then(({ data }) => {
      setUser(data.user);
      setLoading(false);
    });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null);
      if (session?.user) {
        queryClient.invalidateQueries({ queryKey: ["auth", "profile"] });
      }
    });

    return () => subscription.unsubscribe();
  }, [supabase, queryClient]);

  const profile = useQuery<Profile | null>({
    queryKey: ["auth", "profile"],
    queryFn: async () => {
      if (!user) return null;
      const { data } = await supabase
        .from("profiles")
        .select("*")
        .eq("id", user.id)
        .single();
      return data;
    },
    enabled: !!user,
  });

  const signInWithEmail = useCallback(
    async (email: string, password: string) => {
      setError(null);
      const { error } = await supabase.auth.signInWithPassword({ email, password });
      if (error) setError(mapAuthError(error));
      return !error;
    },
    [supabase]
  );

  const signUpWithEmail = useCallback(
    async (email: string, password: string, name: string) => {
      setError(null);
      const { error } = await supabase.auth.signUp({
        email,
        password,
        options: { data: { full_name: name } },
      });
      if (error) setError(mapAuthError(error));
      return !error;
    },
    [supabase]
  );

  const signInWithApple = useCallback(async () => {
    setError(null);
    const { error } = await supabase.auth.signInWithOAuth({
      provider: "apple",
      options: {
        redirectTo: `${window.location.origin}/auth/callback`,
      },
    });
    if (error) setError(mapAuthError(error));
  }, [supabase]);

  const signOut = useCallback(async () => {
    await supabase.auth.signOut();
    queryClient.clear();
  }, [supabase, queryClient]);

  const resetPassword = useCallback(
    async (email: string) => {
      setError(null);
      const { error } = await supabase.auth.resetPasswordForEmail(email);
      if (error) setError(mapAuthError(error));
      return !error;
    },
    [supabase]
  );

  return {
    user,
    profile: profile.data ?? null,
    profileLoading: profile.isPending,
    loading,
    error,
    setError,
    signInWithEmail,
    signUpWithEmail,
    signInWithApple,
    signOut,
    resetPassword,
  };
}
