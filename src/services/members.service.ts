import { supabase } from '../../config/supabase';
import type { Member } from '../types/database';

export const MembersService = {
  async getAll(): Promise<Member[]> {
    const { data, error } = await supabase
      .from('members')
      .select('*')
      .order('created_at', { ascending: false });
    if (error) throw error;
    return data ?? [];
  },

  async getById(id: string): Promise<Member | null> {
    const { data, error } = await supabase
      .from('members').select('*').eq('id', id).single();
    if (error) throw error;
    return data;
  },

  async create(member: Omit<Member, 'id' | 'created_at'>): Promise<Member> {
    const { data, error } = await supabase
      .from('members').insert(member).select().single();
    if (error) throw error;
    return data;
  },

  async update(id: string, updates: Partial<Member>): Promise<Member> {
    const { data, error } = await supabase
      .from('members').update(updates).eq('id', id).select().single();
    if (error) throw error;
    return data;
  },

  async delete(id: string): Promise<void> {
    const { error } = await supabase.from('members').delete().eq('id', id);
    if (error) throw error;
  },

  async search(query: string): Promise<Member[]> {
    const { data, error } = await supabase
      .from('members')
      .select('*')
      .or(`first_name.ilike.%${query}%,last_name.ilike.%${query}%,email.ilike.%${query}%`);
    if (error) throw error;
    return data ?? [];
  },
};
