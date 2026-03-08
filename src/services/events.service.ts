import { supabase } from '../../config/supabase';
import type { ChurchEvent } from '../types/database';

export const EventsService = {
  async getUpcoming(): Promise<ChurchEvent[]> {
    const today = new Date().toISOString().split('T')[0];
    const { data, error } = await supabase
      .from('events')
      .select('*')
      .gte('event_date', today)
      .order('event_date', { ascending: true });
    if (error) throw error;
    return data ?? [];
  },

  async create(event: Omit<ChurchEvent, 'id' | 'created_at'>): Promise<ChurchEvent> {
    const { data, error } = await supabase
      .from('events').insert(event).select().single();
    if (error) throw error;
    return data;
  },

  async delete(id: string): Promise<void> {
    const { error } = await supabase.from('events').delete().eq('id', id);
    if (error) throw error;
  },
};
