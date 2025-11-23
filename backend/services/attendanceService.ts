import { supabase } from '../supabase-api/client';

export const attendanceService = {
    async markAttendance(records: any[]) {
        const { data, error } = await supabase
            .from('attendance')
            .upsert(records)
            .select();
        return { data, error };
    },

    async getAttendance(sectionId: string, date: string) {
        const { data, error } = await supabase
            .from('attendance')
            .select(`
        *,
        student:students(
          *,
          profile:profiles(*)
        )
      `)
            .eq('section_id', sectionId)
            .eq('date', date);
        return { data, error };
    }
};
