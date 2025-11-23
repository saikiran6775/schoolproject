import { supabase } from '../supabase-api/client';

export const teacherService = {
    async getAllTeachers() {
        const { data, error } = await supabase
            .from('teachers')
            .select(`
        *,
        profile:profiles(*)
      `);
        return { data, error };
    },

    async getTeacherById(id: string) {
        const { data, error } = await supabase
            .from('teachers')
            .select(`
        *,
        profile:profiles(*)
      `)
            .eq('id', id)
            .single();
        return { data, error };
    }
};
