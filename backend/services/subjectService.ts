import { supabase } from '../supabase-api/client';

export const subjectService = {
    async getAllSubjects() {
        const { data, error } = await supabase
            .from('subjects')
            .select('*')
            .order('name');
        return { data, error };
    }
};
