import { supabase } from './supabaseClient'

export const getUsers = async () => {
    const { data, error } = await supabase.from('users').select('*')
    if (error) throw error
    return data
}

export const getUserById = async (id: string) => {
    const { data, error } = await supabase.from('users').select('*').eq('id', id).single()
    if (error) throw error
    return data
}
