import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import type Owner from '@ember/owner';
import type { Project, ProjectStatus } from 'dharanish-portfolio/data/projects';
import type {
  Frame,
  GalleryCategory,
  Aspect,
} from 'dharanish-portfolio/data/gallery';
import type { Entry } from 'dharanish-portfolio/data/exploring';
import type {
  InterestGroup,
  Interest,
} from 'dharanish-portfolio/data/interests';
import type { SiteData } from 'dharanish-portfolio/services/portfolio-data';

interface ProjectRow {
  id: string;
  plate: string;
  title: string;
  summary: string;
  status: ProjectStatus;
  year: string;
  stack: string[];
  repo: string | null;
  image: string | null;
  case_study: string | null;
  featured: boolean | null;
  hue: number | null;
}

interface GalleryRow {
  id: string;
  frame: string;
  caption: string;
  category: GalleryCategory;
  aspect: Aspect;
  src: string | null;
  alt: string | null;
  hue: number | null;
}

interface ExploringRow {
  id: string | number;
  topic: string;
  note: string;
}

interface InterestRow {
  id: string;
  title: string;
  note: string;
  items: Interest[] | string;
}

interface SiteRow {
  id: string;
  name: string;
  role: string;
  tagline: string;
  headline_technical: string;
  headline_cinematic: string;
  statement: string;
  availability: string;
  email: string | null;
  github: string | null;
  linkedin: string | null;
  about_greeting?: string | null;
  about_portrait_src?: string | null;
  about_story?: string | null;
  about_experience?: string | null;
  about_studies?: string | null;
  about_focus?: string | null;
  about_tools?: string | null;
  contact_heading?: string | null;
  contact_note?: string | null;
  engineering_heading?: string | null;
  engineering_lede?: string | null;
  engineering_label_filter?: string | null;
  engineering_label_worked?: string | null;
  engineering_label_exploring?: string | null;
  resume_url?: string | null;
}

export default class SupabaseService extends Service {
  @tracked isConnected = false;
  @tracked lastSyncError: string | null = null;
  @tracked isUploading = false;

  readonly #client: SupabaseClient | null = null;

  constructor(owner?: Owner) {
    super(owner);
    if (this.isConfigured) {
      try {
        this.#client = createClient(this.supabaseUrl, this.supabaseKey, {
          auth: {
            persistSession: false,
            autoRefreshToken: false,
            detectSessionInUrl: false,
          },
        });
      } catch (err) {
        console.warn('Failed to initialize Supabase client:', err);
      }
    }
  }

  get supabaseUrl(): string {
    const env = import.meta.env as Record<string, unknown>;
    const rawUrl =
      (typeof env['VITE_SUPABASE_URL'] === 'string'
        ? env['VITE_SUPABASE_URL']
        : '') ||
      (typeof env['API_URL'] === 'string' ? env['API_URL'] : '') ||
      '';

    return rawUrl.trim().replace(/\/rest\/v1\/?$/, '');
  }

  get supabaseKey(): string {
    const env = import.meta.env as Record<string, unknown>;
    return (
      (typeof env['VITE_SUPABASE_ANON_KEY'] === 'string'
        ? env['VITE_SUPABASE_ANON_KEY']
        : '') ||
      (typeof env['SUPABASE_API'] === 'string' ? env['SUPABASE_API'] : '') ||
      ''
    ).trim();
  }

  get isConfigured(): boolean {
    return Boolean(this.supabaseUrl && this.supabaseKey);
  }

  get client(): SupabaseClient | null {
    return this.#client;
  }

  // --- Storage Upload ---
  async uploadAsset(file: File, folder = 'uploads'): Promise<string> {
    const client = this.#client;
    if (!client) {
      throw new Error('Supabase client is not configured.');
    }

    this.isUploading = true;
    try {
      const ext = file.name.split('.').pop() || 'jpg';
      const cleanFileName = file.name
        .replace(/[^a-zA-Z0-9_-]/g, '_')
        .toLowerCase();
      const path = `${folder}/${Date.now()}_${cleanFileName}.${ext}`;

      const { error: uploadError } = await client.storage
        .from('portfolio-assets')
        .upload(path, file, {
          cacheControl: '3600',
          upsert: true,
        });

      if (uploadError) {
        throw uploadError;
      }

      const { data } = client.storage
        .from('portfolio-assets')
        .getPublicUrl(path);

      return data.publicUrl;
    } finally {
      this.isUploading = false;
    }
  }

  // --- Projects ---
  async fetchProjects(): Promise<Project[] | null> {
    const client = this.#client;
    if (!client) return null;

    try {
      const { data, error } = await client
        .from('projects')
        .select('*')
        .order('plate', { ascending: true });

      if (error) throw error;
      const rows = data as ProjectRow[] | null;
      if (!rows || rows.length === 0) return null;

      this.isConnected = true;
      return rows.map((row) => ({
        id: row.id,
        plate: row.plate,
        title: row.title,
        summary: row.summary,
        status: row.status,
        year: row.year,
        stack: Array.isArray(row.stack) ? row.stack : [],
        repo: row.repo || '',
        image: row.image || '',
        caseStudy: row.case_study
          ? row.case_study.split('\n\n')
          : [row.summary],
        featured: Boolean(row.featured),
        hue: typeof row.hue === 'number' ? row.hue : 210,
      }));
    } catch (err: unknown) {
      console.warn('Supabase fetchProjects error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
      return null;
    }
  }

  async syncProjects(projects: Project[]): Promise<void> {
    const client = this.#client;
    if (!client) return;

    try {
      const rows = projects.map((p) => ({
        id: p.id,
        plate: p.plate,
        title: p.title,
        summary: p.summary,
        status: p.status,
        year: p.year,
        stack: p.stack,
        repo: p.repo,
        image: p.image,
        case_study: Array.isArray(p.caseStudy)
          ? p.caseStudy.join('\n\n')
          : String(p.caseStudy || ''),
        featured: Boolean(p.featured),
        hue: p.hue,
        updated_at: new Date().toISOString(),
      }));

      const { error } = await client
        .from('projects')
        .upsert(rows, { onConflict: 'id' });

      if (error) throw error;
      this.isConnected = true;
    } catch (err: unknown) {
      console.warn('Supabase syncProjects error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
    }
  }

  // --- Gallery Frames ---
  async fetchGallery(): Promise<Frame[] | null> {
    const client = this.#client;
    if (!client) return null;

    try {
      const { data, error } = await client
        .from('gallery_frames')
        .select('*')
        .order('frame', { ascending: true });

      if (error) throw error;
      const rows = data as GalleryRow[] | null;
      if (!rows || rows.length === 0) return null;

      this.isConnected = true;
      return rows.map((row) => ({
        id: row.id,
        frame: row.frame,
        caption: row.caption,
        category: row.category,
        aspect: row.aspect,
        src: row.src || '',
        alt: row.alt || undefined,
        hue: typeof row.hue === 'number' ? row.hue : 210,
      }));
    } catch (err: unknown) {
      console.warn('Supabase fetchGallery error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
      return null;
    }
  }

  async syncGallery(frames: Frame[]): Promise<void> {
    const client = this.#client;
    if (!client) return;

    try {
      const rows = frames.map((f) => ({
        id: f.id,
        frame: f.frame,
        caption: f.caption,
        category: f.category,
        aspect: f.aspect,
        src: f.src,
        alt: f.alt || null,
        hue: f.hue,
        updated_at: new Date().toISOString(),
      }));

      const { error } = await client
        .from('gallery_frames')
        .upsert(rows, { onConflict: 'id' });

      if (error) throw error;
      this.isConnected = true;
    } catch (err: unknown) {
      console.warn('Supabase syncGallery error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
    }
  }

  // --- Exploring Entries ---
  async fetchExploring(): Promise<Entry[] | null> {
    const client = this.#client;
    if (!client) return null;

    try {
      const { data, error } = await client
        .from('exploring_entries')
        .select('*')
        .order('id', { ascending: true });

      if (error) throw error;
      const rows = data as ExploringRow[] | null;
      if (!rows || rows.length === 0) return null;

      this.isConnected = true;
      return rows.map((row) => ({
        id: String(row.id),
        topic: row.topic,
        note: row.note,
      }));
    } catch (err: unknown) {
      console.warn('Supabase fetchExploring error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
      return null;
    }
  }

  async syncExploring(entries: Entry[]): Promise<void> {
    const client = this.#client;
    if (!client) return;

    try {
      await client.from('exploring_entries').delete().neq('id', -1);

      const rows = entries.map((e, idx) => ({
        id: idx + 1,
        topic: e.topic,
        note: e.note,
        updated_at: new Date().toISOString(),
      }));

      const { error } = await client.from('exploring_entries').insert(rows);

      if (error) throw error;
      this.isConnected = true;
    } catch (err: unknown) {
      console.warn('Supabase syncExploring error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
    }
  }

  // --- Technical Interests ---
  async fetchInterests(): Promise<InterestGroup[] | null> {
    const client = this.#client;
    if (!client) return null;

    try {
      const { data, error } = await client.from('interest_groups').select('*');

      if (error) throw error;
      const rows = data as InterestRow[] | null;
      if (!rows || rows.length === 0) return null;

      this.isConnected = true;
      return rows.map((row) => ({
        id: row.id,
        title: row.title,
        note: row.note,
        items: Array.isArray(row.items)
          ? row.items
          : typeof row.items === 'string'
            ? (JSON.parse(row.items) as Interest[])
            : [],
      }));
    } catch (err: unknown) {
      console.warn('Supabase fetchInterests error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
      return null;
    }
  }

  async syncInterests(groups: InterestGroup[]): Promise<void> {
    const client = this.#client;
    if (!client) return;

    try {
      const rows = groups.map((g) => ({
        id: g.id,
        title: g.title,
        note: g.note,
        items: g.items,
        updated_at: new Date().toISOString(),
      }));

      const { error } = await client
        .from('interest_groups')
        .upsert(rows, { onConflict: 'id' });

      if (error) throw error;
      this.isConnected = true;
    } catch (err: unknown) {
      console.warn('Supabase syncInterests error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
    }
  }

  // --- Site Profile ---
  async fetchSite(): Promise<Partial<SiteData> | null> {
    const client = this.#client;
    if (!client) return null;

    try {
      const res = await client
        .from('site_settings')
        .select('*')
        .eq('id', 'main')
        .maybeSingle();

      if (res.error) throw res.error;
      const row = res.data as SiteRow | null;
      if (!row) return null;

      this.isConnected = true;
      return {
        name: row.name,
        role: row.role,
        tagline: row.tagline,
        headlineTechnical: row.headline_technical,
        headlineCinematic: row.headline_cinematic,
        statement: row.statement,
        availability: row.availability,
        email: row.email || '',
        github: row.github || '',
        linkedin: row.linkedin || '',
        ...(row.about_greeting ? { aboutGreeting: row.about_greeting } : {}),
        ...(row.about_portrait_src
          ? { aboutPortraitSrc: row.about_portrait_src }
          : {}),
        ...(row.about_story ? { aboutStory: row.about_story } : {}),
        ...(row.about_experience
          ? { aboutExperience: row.about_experience }
          : {}),
        ...(row.about_studies ? { aboutStudies: row.about_studies } : {}),
        ...(row.about_focus ? { aboutFocus: row.about_focus } : {}),
        ...(row.about_tools ? { aboutTools: row.about_tools } : {}),
        ...(row.contact_heading ? { contactHeading: row.contact_heading } : {}),
        ...(row.contact_note ? { contactNote: row.contact_note } : {}),
        ...(row.engineering_heading
          ? { engineeringHeading: row.engineering_heading }
          : {}),
        ...(row.engineering_lede
          ? { engineeringLede: row.engineering_lede }
          : {}),
        ...(row.engineering_label_filter
          ? { engineeringLabelFilter: row.engineering_label_filter }
          : {}),
        ...(row.engineering_label_worked
          ? { engineeringLabelWorked: row.engineering_label_worked }
          : {}),
        ...(row.engineering_label_exploring
          ? { engineeringLabelExploring: row.engineering_label_exploring }
          : {}),
        ...(row.resume_url ? { resumeUrl: row.resume_url } : {}),
      };
    } catch (err: unknown) {
      console.warn('Supabase fetchSite error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
      return null;
    }
  }

  async syncSite(site: SiteData): Promise<void> {
    const client = this.#client;
    if (!client) return;

    try {
      const row = {
        id: 'main',
        name: site.name,
        role: site.role,
        tagline: site.tagline,
        headline_technical: site.headlineTechnical,
        headline_cinematic: site.headlineCinematic,
        statement: site.statement,
        availability: site.availability,
        email: site.email,
        github: site.github,
        linkedin: site.linkedin,
        about_greeting: site.aboutGreeting ?? '',
        about_portrait_src: site.aboutPortraitSrc ?? '',
        about_story: site.aboutStory ?? '',
        about_experience: site.aboutExperience ?? '',
        about_studies: site.aboutStudies ?? '',
        about_focus: site.aboutFocus ?? '',
        about_tools: site.aboutTools ?? '',
        contact_heading: site.contactHeading ?? '',
        contact_note: site.contactNote ?? '',
        engineering_heading: site.engineeringHeading ?? '',
        engineering_lede: site.engineeringLede ?? '',
        engineering_label_filter: site.engineeringLabelFilter ?? '',
        engineering_label_worked: site.engineeringLabelWorked ?? '',
        engineering_label_exploring: site.engineeringLabelExploring ?? '',
        resume_url: site.resumeUrl ?? '',
        updated_at: new Date().toISOString(),
      };

      const { error } = await client
        .from('site_settings')
        .upsert(row, { onConflict: 'id' });

      if (error) throw error;
      this.isConnected = true;
    } catch (err: unknown) {
      console.warn('Supabase syncSite error:', err);
      this.lastSyncError = err instanceof Error ? err.message : String(err);
    }
  }
}
