import { supabase } from '../supabase-api/client';

export const homeworkService = {
    async createHomework(homeworkData: any) {
        const { data, error } = await supabase
            .from('homework')
            .insert(homeworkData)
            .select()
            .single();
        return { data, error };
    },

    async getHomeworkBySection(sectionId: string) {
        const { data, error } = await supabase
            .from('homework')
            .select(`
        *,
        subject:subjects(*),
        teacher:teachers(
          *,
          profile:profiles(*)
        )
      `)
            .eq('section_id', sectionId)
            .order('due_date', { ascending: true });
        return { data, error };
    }
};
