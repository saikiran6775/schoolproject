import { supabase } from '../supabase-api/client';

export const feeService = {
    async getStudentFees(studentId: string) {
        const { data, error } = await supabase
            .from('student_fees')
            .select(`
        *,
        fee_structure:fee_structures(*)
      `)
            .eq('student_id', studentId);
        return { data, error };
    }
};
