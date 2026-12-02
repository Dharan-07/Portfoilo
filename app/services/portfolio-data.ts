import Service, { service } from '@ember/service';
import { tracked } from '@glimmer/tracking';
import type Owner from '@ember/owner';
import { site as defaultSite } from 'dharanish-portfolio/data/site';
import {
  projects as defaultProjects,
  type Project,
} from 'dharanish-portfolio/data/projects';
import {
  frames as defaultFrames,
  type Frame,
} from 'dharanish-portfolio/data/gallery';
import {
  exploring as defaultExploring,
  type Entry,
} from 'dharanish-portfolio/data/exploring';
import {
  interestGroups as defaultInterests,
  type InterestGroup,
} from 'dharanish-portfolio/data/interests';
import type SupabaseService from 'dharanish-portfolio/services/supabase';

const STORAGE_KEY = 'dharanish_portfolio_custom_data_v1';

export type SiteData = typeof defaultSite;

export default class PortfolioDataService extends Service {
  @service declare supabase: SupabaseService;

  @tracked site: SiteData = defaultSite;
  @tracked projects: Project[] = defaultProjects;
  @tracked frames: Frame[] = defaultFrames;
  @tracked exploring: Entry[] = defaultExploring;
  @tracked interests: InterestGroup[] = defaultInterests;
  @tracked isCustomized = false;
  @tracked isSyncing = false;

  constructor(owner?: Owner) {
    super(owner);
    this.loadFromStorage();
    void this.loadFromSupabase();
  }

  get featuredProject(): Project {
    return (
      this.projects.find((p) => p.featured) ??
      this.projects[0] ??
      defaultProjects[0]!
    );
  }

  get catalogueProjects(): Project[] {
    return this.projects.filter((p) => !p.featured);
  }

  loadFromStorage() {
    if (typeof window === 'undefined' || !window.localStorage) return;
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw) as {
          site?: SiteData;
          projects?: Project[];
          frames?: Frame[];
          exploring?: Entry[];
          interests?: InterestGroup[];
        };
        if (parsed.site) this.site = { ...defaultSite, ...parsed.site };
        if (Array.isArray(parsed.projects)) this.projects = parsed.projects;
        if (Array.isArray(parsed.frames)) {
          const withImages = parsed.frames.filter((f) =>
            Boolean(f.src && f.src.trim() !== ''),
          );
          this.frames = withImages.length > 0 ? withImages : defaultFrames;
        }
        if (Array.isArray(parsed.exploring)) this.exploring = parsed.exploring;
        if (Array.isArray(parsed.interests)) this.interests = parsed.interests;
        this.isCustomized = true;
      }
    } catch (e) {
      console.warn('Failed to load customized portfolio data', e);
    }
  }

  async loadFromSupabase(): Promise<void> {
    if (typeof window === 'undefined') return;
    if (!this.supabase?.isConfigured) return;

    this.isSyncing = true;
    try {
      const [
        remoteProjects,
        remoteFrames,
        remoteExploring,
        remoteSite,
        remoteInterests,
      ] = await Promise.all([
        this.supabase.fetchProjects(),
        this.supabase.fetchGallery(),
        this.supabase.fetchExploring(),
        this.supabase.fetchSite(),
        this.supabase.fetchInterests(),
      ]);

      if (remoteProjects && remoteProjects.length > 0) {
        this.projects = remoteProjects;
      }
      if (remoteFrames && remoteFrames.length > 0) {
        const withImages = remoteFrames.filter((f) =>
          Boolean(f.src && f.src.trim() !== ''),
        );
        if (withImages.length > 0) {
          this.frames = withImages;
        }
      }
      if (remoteExploring && remoteExploring.length > 0) {
        this.exploring = remoteExploring;
      }
      if (remoteSite) {
        this.site = { ...defaultSite, ...remoteSite };
      }
      if (remoteInterests && remoteInterests.length > 0) {
        this.interests = remoteInterests;
      }

      if (
        remoteProjects ||
        remoteFrames ||
        remoteExploring ||
        remoteSite ||
        remoteInterests
      ) {
        this.saveToStorage();
        this.isCustomized = true;
      }
    } catch (e) {
      console.warn('Failed to fetch data from Supabase backend:', e);
    } finally {
      this.isSyncing = false;
    }
  }

  saveToStorage() {
    if (typeof window === 'undefined' || !window.localStorage) return;
    try {
      const payload = {
        site: this.site,
        projects: this.projects,
        frames: this.frames,
        exploring: this.exploring,
        interests: this.interests,
      };
      localStorage.setItem(STORAGE_KEY, JSON.stringify(payload));
      this.isCustomized = true;
    } catch (e) {
      console.error('Failed to save portfolio data', e);
    }
  }

  resetToDefaults() {
    if (typeof window !== 'undefined' && window.localStorage) {
      localStorage.removeItem(STORAGE_KEY);
    }
    this.site = defaultSite;
    this.projects = defaultProjects;
    this.frames = defaultFrames;
    this.exploring = defaultExploring;
    this.interests = defaultInterests;
    this.isCustomized = false;
  }

  // --- Interests CRUD ---
  updateInterestGroup(id: string, updates: Partial<InterestGroup>) {
    this.interests = this.interests.map((g) =>
      g.id === id ? { ...g, ...updates } : g,
    );
    this.saveToStorage();
  }

  addInterestGroup(group: InterestGroup) {
    this.interests = [...this.interests, group];
    this.saveToStorage();
  }

  deleteInterestGroup(id: string) {
    this.interests = this.interests.filter((g) => g.id !== id);
    this.saveToStorage();
  }

  // --- Site profile ---
  updateSite(updates: Partial<SiteData>) {
    this.site = { ...this.site, ...updates };
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncSite(this.site);
    }
  }

  // --- Projects CRUD ---
  addProject(project: Project) {
    this.projects = [project, ...this.projects];
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncProjects(this.projects);
    }
  }

  updateProject(id: string, updates: Partial<Project>) {
    this.projects = this.projects.map((p) =>
      p.id === id ? { ...p, ...updates } : p,
    );
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncProjects(this.projects);
    }
  }

  deleteProject(id: string) {
    this.projects = this.projects.filter((p) => p.id !== id);
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncProjects(this.projects);
    }
  }

  // --- Gallery CRUD ---
  addFrame(frame: Frame) {
    this.frames = [...this.frames, frame];
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncGallery(this.frames);
    }
  }

  updateFrame(id: string, updates: Partial<Frame>) {
    this.frames = this.frames.map((f) =>
      f.id === id ? { ...f, ...updates } : f,
    );
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncGallery(this.frames);
    }
  }

  deleteFrame(id: string) {
    this.frames = this.frames.filter((f) => f.id !== id);
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncGallery(this.frames);
    }
  }

  // --- Exploring CRUD ---
  addExploring(entry: Entry) {
    this.exploring = [entry, ...this.exploring];
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncExploring(this.exploring);
    }
  }

  updateExploring(index: number, updates: Partial<Entry>) {
    this.exploring = this.exploring.map((e, idx) =>
      idx === index ? { ...e, ...updates } : e,
    );
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncExploring(this.exploring);
    }
  }

  deleteExploring(index: number) {
    this.exploring = this.exploring.filter((_, idx) => idx !== index);
    this.saveToStorage();
    if (this.supabase?.isConfigured) {
      void this.supabase.syncExploring(this.exploring);
    }
  }

  // --- Export helpers ---
  exportJson(): string {
    return JSON.stringify(
      {
        site: this.site,
        projects: this.projects,
        frames: this.frames,
        exploring: this.exploring,
      },
      null,
      2,
    );
  }
}
