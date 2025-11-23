import { supabase } from '../supabase-api/client';

export const examService = {
    async getExams() {
        const { data, error } = await supabase
            .from('exams')
            .select('*')
            .order('start_date', { ascending: false });
        return { data, error };
    }
};
