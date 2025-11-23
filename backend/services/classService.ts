import { supabase } from '../supabase-api/client';

export const classService = {
    async getAllClasses() {
        const { data, error } = await supabase
            .from('classes')
            .select(`
        *,
        sections(*)
      `)
            .order('name');
        return { data, error };
    },

    async getAcademicYears() {
        const { data, error } = await supabase
            .from('academic_years')
            .select('*')
            .order('start_date', { ascending: false });
        return { data, error };
    }
};
