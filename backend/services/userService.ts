import { supabase } from '../supabase-api/client';

export const userService = {
    async getProfile() {
        const { data: { user } } = await supabase.auth.getUser();
        if (!user) return { data: null, error: 'No user logged in' };

        const { data, error } = await supabase
            .from('profiles')
            .select('*')
            .eq('id', user.id)
            .single();

        return { data, error };
    },

    async updateProfile(updates: any) {
        const { data: { user } } = await supabase.auth.getUser();
        if (!user) return { error: 'No user logged in' };

        const { data, error } = await supabase
            .from('profiles')
            .update(updates)
            .eq('id', user.id)
            .select()
            .single();

        return { data, error };
    }
};
