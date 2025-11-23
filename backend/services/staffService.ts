import { supabase } from '../supabase-api/client';

export const staffService = {
    async getAllStaff() {
        const { data, error } = await supabase
            .from('staff')
            .select(`
        *,
        profile:profiles(*)
      `);
        return { data, error };
    }
};
