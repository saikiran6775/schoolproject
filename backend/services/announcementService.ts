import { supabase } from '../supabase-api/client';

export const announcementService = {
    async getAnnouncements() {
        const { data, error } = await supabase
            .from('announcements')
            .select(`
        *,
        author:profiles(*)
      `)
            .eq('is_published', true)
            .order('created_at', { ascending: false });
        return { data, error };
    }
};
