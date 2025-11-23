import { supabase } from '../supabase-api/client';

export const studentService = {
    async getAllStudents() {
        const { data, error } = await supabase
            .from('students')
            .select(`
        *,
        profile:profiles(*)
      `);
        return { data, error };
    },

    async getStudentById(id: string) {
        const { data, error } = await supabase
            .from('students')
            .select(`
        *,
        profile:profiles(*),
        section:sections(*),
        parents:student_parents(
          parent:parents(
            *,
            profile:profiles(*)
          )
        )
      `)
            .eq('id', id)
            .single();
        return { data, error };
    },

    async createStudent(studentData: any) {
        // Note: Creating a student usually involves creating a profile first or linking to an existing one.
        // This is a simplified version.
        const { data, error } = await supabase
            .from('students')
            .insert(studentData)
            .select()
            .single();
        return { data, error };
    },

    async updateStudent(id: string, updates: any) {
        const { data, error } = await supabase
            .from('students')
            .update(updates)
            .eq('id', id)
            .select()
            .single();
        return { data, error };
    }
};
