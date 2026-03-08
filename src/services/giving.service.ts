import { supabase } from '../../config/supabase';
import type { Giving } from '../types/database';

export const GivingService = {
  async getAll(): Promise<Giving[]> {
    const { data, error } = await supabase
      .from('giving')
      .select('*, members(first_name, last_name)')
      .order('giving_date', { ascending: false });
    if (error) throw error;
    return data ?? [];
  },

  async getMonthlyTotal(month: string): Promise<number> {
    const { data, error } = await supabase
      .from('giving')
      .select('amount')
      .gte('giving_date', `${month}-01`)
      .lte('giving_date', `${month}-31`);
    if (error) throw error;
    return (data ?? []).reduce((sum, g) => sum + g.amount, 0);
  },

  async record(giving: Omit<Giving, 'id' | 'created_at'>): Promise<Giving> {
    const { data, error } = await supabase
      .from('giving').insert(giving).select().single();
    if (error) throw error;
    return data;
  },
};
