import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { service } from '@ember/service';
import { eq, or } from 'ember-truth-helpers';
import type Owner from '@ember/owner';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';
import type AuthService from 'dharanish-portfolio/services/auth';
import type SupabaseService from 'dharanish-portfolio/services/supabase';
import type { SiteData } from 'dharanish-portfolio/services/portfolio-data';
import type { Project, ProjectStatus } from 'dharanish-portfolio/data/projects';
import {
  galleryCategories,
  type Frame,
  type GalleryCategory,
  type Aspect,
} from 'dharanish-portfolio/data/gallery';
import type { Entry } from 'dharanish-portfolio/data/exploring';
import type {
  InterestGroup,
  Interest,
} from 'dharanish-portfolio/data/interests';

type Tab =
  'projects' | 'gallery' | 'exploring' | 'site' | 'interests' | 'export';

export default class AdminTemplate extends Component {
  @service declare portfolioData: PortfolioDataService;
  @service declare auth: AuthService;
  @service declare supabase: SupabaseService;

  @tracked activeTab: Tab = 'projects';
  @tracked statusMessage = '';

  // Auth form state
  @tracked loginEmail = '';
  @tracked loginPassword = '';
  @tracked rememberSession = false;
  @tracked showPassword = false;

  // Project editing
  @tracked editingProjectId: string | null = null;
  @tracked isAddingProject = false;
  @tracked projectTitle = '';
  @tracked projectPlate = '';
  @tracked projectSummary = '';
  @tracked projectStatus: ProjectStatus = 'In development';
  @tracked projectYear = '2026';
  @tracked projectStack = '';
  @tracked projectRepo = '';
  @tracked projectImage = '';
  @tracked projectCaseStudy = '';
  @tracked projectFeatured = false;
  @tracked projectHue = 210;

  // Gallery editing
  @tracked editingFrameId: string | null = null;
  @tracked isAddingFrame = false;
  @tracked frameNumber = '';
  @tracked frameCaption = '';
  @tracked frameCategory: GalleryCategory = 'Photography';
  @tracked frameAspect: Aspect = 'landscape';
  @tracked frameSrc = '';
  @tracked frameAlt = '';
  @tracked frameHue = 210;

  // Exploring editing
  @tracked editingExploringIndex: number | null = null;
  @tracked isAddingExploring = false;
  @tracked exploringTopic = '';
  @tracked exploringNote = '';

  // Site editing
  @tracked siteName = '';
  @tracked siteRole = '';
  @tracked siteTagline = '';
  @tracked siteHeadlineTechnical = '';
  @tracked siteHeadlineCinematic = '';
  @tracked siteStatement = '';
  @tracked siteAvailability = '';
  @tracked siteEmail = '';
  @tracked siteGithub = '';
  @tracked siteLinkedin = '';
  @tracked siteAboutGreeting = '';
  @tracked siteAboutPortraitSrc = '';
  @tracked siteAboutStory = '';
  @tracked siteAboutExperience = '';
  @tracked siteAboutStudies = '';
  @tracked siteAboutFocus = '';
  @tracked siteAboutTools = '';
  @tracked siteContactHeading = '';
  @tracked siteContactNote = '';
  @tracked siteEngineeringHeading = '';
  @tracked siteEngineeringLede = '';
  @tracked siteEngineeringLabelFilter = '';
  @tracked siteEngineeringLabelWorked = '';
  @tracked siteEngineeringLabelExploring = '';
  @tracked siteResumeUrl = '';

  // Interests editing
  @tracked editingInterestGroupId: string | null = null;
  @tracked isAddingInterestGroup = false;
  @tracked interestGroupTitle = '';
  @tracked interestGroupNote = '';
  @tracked interestGroupWorked = '';
  @tracked interestGroupExploring = '';

  readonly aspectOptions: Aspect[] = [
    'landscape',
    'wide',
    'portrait',
    'square',
    'tall',
  ];
  readonly categoryOptions = galleryCategories;

  constructor(owner: Owner, args: Record<string, unknown>) {
    super(owner, args);
    this.syncSiteFields();
  }

  @action
  setLoginEmail(e: Event) {
    this.loginEmail = (e.target as HTMLInputElement).value;
  }

  @action
  setLoginPassword(e: Event) {
    this.loginPassword = (e.target as HTMLInputElement).value;
  }

  @action
  setRememberSession(e: Event) {
    this.rememberSession = (e.target as HTMLInputElement).checked;
  }

  @action
  toggleShowPassword() {
    this.showPassword = !this.showPassword;
  }

  @action
  async handleLogin(e: SubmitEvent) {
    e.preventDefault();
    await this.auth.signIn(
      this.loginEmail,
      this.loginPassword,
      this.rememberSession,
    );
  }

  @action
  async handleSignOut() {
    await this.auth.signOut();
  }

  syncSiteFields() {
    const s = this.portfolioData.site;
    this.siteName = s.name;
    this.siteRole = s.role;
    this.siteTagline = s.tagline;
    this.siteHeadlineTechnical = s.headlineTechnical;
    this.siteHeadlineCinematic = s.headlineCinematic;
    this.siteStatement = s.statement;
    this.siteAvailability = s.availability;
    this.siteEmail = s.email;
    this.siteGithub = s.github;
    this.siteLinkedin = s.linkedin;
    this.siteAboutGreeting = s.aboutGreeting ?? '';
    this.siteAboutPortraitSrc = s.aboutPortraitSrc ?? '';
    this.siteAboutStory = s.aboutStory ?? '';
    this.siteAboutExperience = s.aboutExperience ?? '';
    this.siteAboutStudies = s.aboutStudies ?? '';
    this.siteAboutFocus = s.aboutFocus ?? '';
    this.siteAboutTools = s.aboutTools ?? '';
    this.siteContactHeading = s.contactHeading ?? '';
    this.siteContactNote = s.contactNote ?? '';
    this.siteEngineeringHeading = s.engineeringHeading ?? '';
    this.siteEngineeringLede = s.engineeringLede ?? '';
    this.siteEngineeringLabelFilter = s.engineeringLabelFilter ?? '';
    this.siteEngineeringLabelWorked = s.engineeringLabelWorked ?? '';
    this.siteEngineeringLabelExploring = s.engineeringLabelExploring ?? '';
    this.siteResumeUrl = s.resumeUrl ?? '';
  }

  get exportJsonString(): string {
    return this.portfolioData.exportJson();
  }

  @action
  setTab(tab: Tab) {
    this.activeTab = tab;
    this.statusMessage = '';
    if (tab === 'site' || tab === 'interests') {
      this.syncSiteFields();
    }
  }

  // --- Project actions ---
  @action
  startAddProject() {
    this.isAddingProject = true;
    this.editingProjectId = null;
    const nextNum = this.portfolioData.projects.length + 1;
    this.projectPlate = nextNum < 10 ? `0${nextNum}` : `${nextNum}`;
    this.projectTitle = '';
    this.projectSummary = '';
    this.projectStatus = 'In development';
    this.projectYear = String(new Date().getFullYear());
    this.projectStack = '';
    this.projectRepo = '';
    this.projectImage = '';
    this.projectCaseStudy = '';
    this.projectFeatured = false;
    this.projectHue = 210;
  }

  @action
  startEditProject(proj: Project) {
    this.editingProjectId = proj.id;
    this.isAddingProject = false;
    this.projectPlate = proj.plate;
    this.projectTitle = proj.title;
    this.projectSummary = proj.summary;
    this.projectStatus = proj.status;
    this.projectYear = proj.year;
    this.projectStack = proj.stack.join(', ');
    this.projectRepo = proj.repo;
    this.projectImage = proj.image;
    this.projectCaseStudy = proj.caseStudy.join('\n\n');
    this.projectFeatured = Boolean(proj.featured);
    this.projectHue = proj.hue;
  }

  @action
  cancelProjectForm() {
    this.isAddingProject = false;
    this.editingProjectId = null;
  }

  @action
  saveProject(e: SubmitEvent) {
    e.preventDefault();
    const stack = this.projectStack
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);

    const caseStudy = this.projectCaseStudy
      .split('\n\n')
      .map((p) => p.trim())
      .filter(Boolean);

    const projectData: Project = {
      id: this.editingProjectId || `proj-${Date.now()}`,
      plate: this.projectPlate || '01',
      title: this.projectTitle || 'Untitled Project',
      summary: this.projectSummary || '',
      status: this.projectStatus,
      year: this.projectYear || String(new Date().getFullYear()),
      stack: stack.length > 0 ? stack : ['Backend'],
      repo: this.projectRepo || '',
      image: this.projectImage || '',
      caseStudy: caseStudy.length > 0 ? caseStudy : [this.projectSummary],
      hue: this.projectHue,
      featured: this.projectFeatured,
    };

    if (this.isAddingProject) {
      this.portfolioData.addProject(projectData);
      this.statusMessage = `Added project: "${projectData.title}"`;
    } else if (this.editingProjectId) {
      this.portfolioData.updateProject(this.editingProjectId, projectData);
      this.statusMessage = `Updated project: "${projectData.title}"`;
    }

    this.isAddingProject = false;
    this.editingProjectId = null;
  }

  @action
  deleteProject(id: string, title: string) {
    if (confirm(`Are you sure you want to delete project: "${title}"?`)) {
      this.portfolioData.deleteProject(id);
      this.statusMessage = `Deleted project: "${title}"`;
    }
  }

  // --- Gallery actions ---
  @action
  startAddFrame() {
    this.isAddingFrame = true;
    this.editingFrameId = null;
    const num = this.portfolioData.frames.length + 1;
    this.frameNumber = num < 10 ? `0${num}` : `${num}`;
    this.frameCaption = '';
    this.frameCategory = 'Photography';
    this.frameAspect = 'landscape';
    this.frameSrc = '';
    this.frameAlt = '';
    this.frameHue = 210;
  }

  @action
  startEditFrame(frame: Frame) {
    this.editingFrameId = frame.id;
    this.isAddingFrame = false;
    this.frameNumber = frame.frame;
    this.frameCaption = frame.caption;
    this.frameCategory = frame.category;
    this.frameAspect = frame.aspect;
    this.frameSrc = frame.src;
    this.frameAlt = frame.alt || '';
    this.frameHue = frame.hue;
  }

  @action
  cancelFrameForm() {
    this.isAddingFrame = false;
    this.editingFrameId = null;
  }

  @action
  saveFrame(e: SubmitEvent) {
    e.preventDefault();
    const frameData: Frame = {
      id: this.editingFrameId || `frame-${Date.now()}`,
      frame: this.frameNumber || '01',
      caption: this.frameCaption || 'Untitled Shot',
      category: this.frameCategory,
      aspect: this.frameAspect,
      src: this.frameSrc || '',
      alt: this.frameAlt || undefined,
      hue: this.frameHue,
    };

    if (this.isAddingFrame) {
      this.portfolioData.addFrame(frameData);
      this.statusMessage = `Added shot: "${frameData.caption}"`;
    } else if (this.editingFrameId) {
      this.portfolioData.updateFrame(this.editingFrameId, frameData);
      this.statusMessage = `Updated shot: "${frameData.caption}"`;
    }

    this.isAddingFrame = false;
    this.editingFrameId = null;
  }

  @action
  deleteFrame(id: string, caption: string) {
    if (confirm(`Are you sure you want to delete frame: "${caption}"?`)) {
      this.portfolioData.deleteFrame(id);
      this.statusMessage = `Deleted frame: "${caption}"`;
    }
  }

  // --- Exploring actions ---
  @action
  startAddExploring() {
    this.isAddingExploring = true;
    this.editingExploringIndex = null;
    this.exploringTopic = '';
    this.exploringNote = '';
  }

  @action
  startEditExploring(entry: Entry, idx: number) {
    this.editingExploringIndex = idx;
    this.isAddingExploring = false;
    this.exploringTopic = entry.topic;
    this.exploringNote = entry.note;
  }

  @action
  cancelExploringForm() {
    this.isAddingExploring = false;
    this.editingExploringIndex = null;
  }

  @action
  saveExploring(e: SubmitEvent) {
    e.preventDefault();
    const entryData: Entry = {
      id: `exp-${Date.now()}`,
      topic: this.exploringTopic || 'New Exploration',
      note: this.exploringNote || '',
    };

    if (this.isAddingExploring) {
      this.portfolioData.addExploring(entryData);
      this.statusMessage = `Added exploration: "${entryData.topic}"`;
    } else if (this.editingExploringIndex !== null) {
      this.portfolioData.updateExploring(this.editingExploringIndex, entryData);
      this.statusMessage = `Updated exploration: "${entryData.topic}"`;
    }

    this.isAddingExploring = false;
    this.editingExploringIndex = null;
  }

  @action
  deleteExploring(idx: number, topic: string) {
    if (confirm(`Delete entry "${topic}"?`)) {
      this.portfolioData.deleteExploring(idx);
      this.statusMessage = `Deleted exploration: "${topic}"`;
    }
  }

  // --- Site profile actions ---
  @action
  saveSiteProfile(e?: Event) {
    if (e) e.preventDefault();
    const updates: Partial<SiteData> = {
      name: this.siteName,
      role: this.siteRole,
      tagline: this.siteTagline,
      headlineTechnical: this.siteHeadlineTechnical,
      headlineCinematic: this.siteHeadlineCinematic,
      statement: this.siteStatement,
      availability: this.siteAvailability,
      email: this.siteEmail,
      github: this.siteGithub,
      linkedin: this.siteLinkedin,
      aboutGreeting: this.siteAboutGreeting,
      aboutPortraitSrc: this.siteAboutPortraitSrc,
      aboutStory: this.siteAboutStory,
      aboutExperience: this.siteAboutExperience,
      aboutStudies: this.siteAboutStudies,
      aboutFocus: this.siteAboutFocus,
      aboutTools: this.siteAboutTools,
      contactHeading: this.siteContactHeading,
      contactNote: this.siteContactNote,
      engineeringHeading: this.siteEngineeringHeading,
      engineeringLede: this.siteEngineeringLede,
      engineeringLabelFilter: this.siteEngineeringLabelFilter,
      engineeringLabelWorked: this.siteEngineeringLabelWorked,
      engineeringLabelExploring: this.siteEngineeringLabelExploring,
      resumeUrl: this.siteResumeUrl,
    };
    this.portfolioData.updateSite(updates);
    this.statusMessage = 'Site details successfully saved!';
  }

  @action
  resetAll() {
    if (
      confirm(
        'Are you sure you want to reset all modifications back to default data files?',
      )
    ) {
      this.portfolioData.resetToDefaults();
      this.syncSiteFields();
      this.statusMessage = 'Reset all data back to original defaults.';
    }
  }

  @action
  copyJson() {
    const json = this.portfolioData.exportJson();
    void navigator.clipboard.writeText(json).then(() => {
      this.statusMessage = 'JSON copied to clipboard!';
    });
  }

  @action
  downloadJson() {
    const json = this.portfolioData.exportJson();
    const blob = new Blob([json], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `portfolio-data-${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    URL.revokeObjectURL(url);
    this.statusMessage = 'JSON file download initiated.';
  }

  @action
  async syncAllToSupabase() {
    if (!this.supabase.isConfigured) {
      alert('Supabase is not configured yet. Please check your .env settings.');
      return;
    }
    this.statusMessage = 'Syncing all portfolio data to Supabase...';
    try {
      await Promise.all([
        this.supabase.syncProjects(this.portfolioData.projects),
        this.supabase.syncGallery(this.portfolioData.frames),
        this.supabase.syncExploring(this.portfolioData.exploring),
        this.supabase.syncInterests(this.portfolioData.interests),
        this.supabase.syncSite(this.portfolioData.site),
      ]);
      this.statusMessage = 'Successfully synced all data to Supabase cloud!';
    } catch (err) {
      this.statusMessage = `Sync failed: ${err instanceof Error ? err.message : String(err)}`;
    }
  }

  // Form field input handlers
  @action setProjectTitle(e: Event) {
    this.projectTitle = (e.target as HTMLInputElement).value;
  }
  @action setProjectPlate(e: Event) {
    this.projectPlate = (e.target as HTMLInputElement).value;
  }
  @action setProjectSummary(e: Event) {
    this.projectSummary = (e.target as HTMLInputElement).value;
  }
  @action setProjectStatus(e: Event) {
    this.projectStatus = (e.target as HTMLSelectElement).value as ProjectStatus;
  }
  @action setProjectYear(e: Event) {
    this.projectYear = (e.target as HTMLInputElement).value;
  }
  @action setProjectStack(e: Event) {
    this.projectStack = (e.target as HTMLInputElement).value;
  }
  @action setProjectRepo(e: Event) {
    this.projectRepo = (e.target as HTMLInputElement).value;
  }
  @action setProjectImage(e: Event) {
    this.projectImage = (e.target as HTMLInputElement).value;
  }
  @action
  async onProjectFileUpload(e: Event) {
    const input = e.target as HTMLInputElement;
    const file = input.files?.[0];
    if (!file) return;

    if (this.supabase.isConfigured) {
      try {
        this.statusMessage = 'Uploading project image to Supabase Storage...';
        const publicUrl = await this.supabase.uploadAsset(file, 'projects');
        this.projectImage = publicUrl;
        this.statusMessage = 'Project image uploaded to Supabase!';
        return;
      } catch (err) {
        console.warn('Supabase upload failed, falling back to data URL:', err);
      }
    }

    const reader = new FileReader();
    reader.onload = () => {
      this.projectImage = reader.result as string;
    };
    reader.readAsDataURL(file);
  }
  @action setProjectCaseStudy(e: Event) {
    this.projectCaseStudy = (e.target as HTMLTextAreaElement).value;
  }
  @action setProjectFeatured(e: Event) {
    this.projectFeatured = (e.target as HTMLInputElement).checked;
  }
  @action setProjectHue(e: Event) {
    this.projectHue = Number((e.target as HTMLInputElement).value) || 210;
  }

  @action setFrameNumber(e: Event) {
    this.frameNumber = (e.target as HTMLInputElement).value;
  }
  @action setFrameCaption(e: Event) {
    this.frameCaption = (e.target as HTMLInputElement).value;
  }
  @action setFrameCategory(e: Event) {
    this.frameCategory = (e.target as HTMLSelectElement)
      .value as GalleryCategory;
  }
  @action setFrameAspect(e: Event) {
    this.frameAspect = (e.target as HTMLSelectElement).value as Aspect;
  }
  @action setFrameSrc(e: Event) {
    this.frameSrc = (e.target as HTMLInputElement).value;
  }
  @action
  async onFrameFileUpload(e: Event) {
    const input = e.target as HTMLInputElement;
    const file = input.files?.[0];
    if (!file) return;

    if (!this.frameAlt) {
      this.frameAlt = file.name.replace(/\.[^/.]+$/, '').replace(/[-_]/g, ' ');
    }

    if (this.supabase.isConfigured) {
      try {
        this.statusMessage = 'Uploading photograph to Supabase Storage...';
        const publicUrl = await this.supabase.uploadAsset(file, 'gallery');
        this.frameSrc = publicUrl;
        this.statusMessage = 'Photograph uploaded to Supabase!';
        return;
      } catch (err) {
        console.warn('Supabase upload failed, falling back to data URL:', err);
      }
    }

    const reader = new FileReader();
    reader.onload = () => {
      this.frameSrc = reader.result as string;
    };
    reader.readAsDataURL(file);
  }

  @action
  async onAboutPortraitUpload(e: Event) {
    const input = e.target as HTMLInputElement;
    const file = input.files?.[0];
    if (!file) return;

    if (this.supabase.isConfigured) {
      try {
        this.statusMessage =
          'Uploading portrait photograph to Supabase Storage...';
        const publicUrl = await this.supabase.uploadAsset(file, 'portrait');
        this.siteAboutPortraitSrc = publicUrl;
        this.statusMessage = 'Portrait photograph uploaded to Supabase!';
        return;
      } catch (err) {
        console.warn('Supabase upload failed, falling back to data URL:', err);
      }
    }

    const reader = new FileReader();
    reader.onload = () => {
      this.siteAboutPortraitSrc = reader.result as string;
    };
    reader.readAsDataURL(file);
  }

  @action
  async onResumeFileUpload(e: Event) {
    const input = e.target as HTMLInputElement;
    const file = input.files?.[0];
    if (!file) return;

    if (this.supabase.isConfigured) {
      try {
        this.statusMessage = 'Uploading Resume document to Supabase Storage...';
        const publicUrl = await this.supabase.uploadAsset(file, 'documents');
        this.siteResumeUrl = publicUrl;
        this.statusMessage = 'Resume document uploaded to Supabase!';
        return;
      } catch (err) {
        console.warn('Supabase upload failed, falling back to data URL:', err);
      }
    }

    const reader = new FileReader();
    reader.onload = () => {
      this.siteResumeUrl = reader.result as string;
    };
    reader.readAsDataURL(file);
  }

  @action setSiteResumeUrl(e: Event) {
    this.siteResumeUrl = (e.target as HTMLInputElement).value;
  }
  @action setFrameAlt(e: Event) {
    this.frameAlt = (e.target as HTMLInputElement).value;
  }
  @action setFrameHue(e: Event) {
    this.frameHue = Number((e.target as HTMLInputElement).value) || 210;
  }

  @action setExploringTopic(e: Event) {
    this.exploringTopic = (e.target as HTMLInputElement).value;
  }
  @action setExploringNote(e: Event) {
    this.exploringNote = (e.target as HTMLTextAreaElement).value;
  }

  @action setSiteName(e: Event) {
    this.siteName = (e.target as HTMLInputElement).value;
  }
  @action setSiteRole(e: Event) {
    this.siteRole = (e.target as HTMLInputElement).value;
  }
  @action setSiteTagline(e: Event) {
    this.siteTagline = (e.target as HTMLInputElement).value;
  }
  @action setSiteHeadlineTechnical(e: Event) {
    this.siteHeadlineTechnical = (e.target as HTMLInputElement).value;
  }
  @action setSiteHeadlineCinematic(e: Event) {
    this.siteHeadlineCinematic = (e.target as HTMLInputElement).value;
  }
  @action setSiteStatement(e: Event) {
    this.siteStatement = (e.target as HTMLTextAreaElement).value;
  }
  @action setSiteAvailability(e: Event) {
    this.siteAvailability = (e.target as HTMLInputElement).value;
  }
  @action setSiteEmail(e: Event) {
    this.siteEmail = (e.target as HTMLInputElement).value;
  }
  @action setSiteGithub(e: Event) {
    this.siteGithub = (e.target as HTMLInputElement).value;
  }
  @action setSiteLinkedin(e: Event) {
    this.siteLinkedin = (e.target as HTMLInputElement).value;
  }

  @action setSiteAboutGreeting(e: Event) {
    this.siteAboutGreeting = (e.target as HTMLInputElement).value;
  }
  @action setSiteAboutPortraitSrc(e: Event) {
    this.siteAboutPortraitSrc = (e.target as HTMLInputElement).value;
  }
  @action setSiteAboutStory(e: Event) {
    this.siteAboutStory = (e.target as HTMLTextAreaElement).value;
  }
  @action setSiteAboutExperience(e: Event) {
    this.siteAboutExperience = (e.target as HTMLTextAreaElement).value;
  }
  @action setSiteAboutStudies(e: Event) {
    this.siteAboutStudies = (e.target as HTMLTextAreaElement).value;
  }
  @action setSiteAboutFocus(e: Event) {
    this.siteAboutFocus = (e.target as HTMLTextAreaElement).value;
  }
  @action setSiteAboutTools(e: Event) {
    this.siteAboutTools = (e.target as HTMLInputElement).value;
  }
  @action setSiteContactHeading(e: Event) {
    this.siteContactHeading = (e.target as HTMLInputElement).value;
  }
  @action setSiteContactNote(e: Event) {
    this.siteContactNote = (e.target as HTMLTextAreaElement).value;
  }
  @action setSiteEngineeringHeading(e: Event) {
    this.siteEngineeringHeading = (e.target as HTMLInputElement).value;
  }
  @action setSiteEngineeringLede(e: Event) {
    this.siteEngineeringLede = (e.target as HTMLTextAreaElement).value;
  }
  @action setSiteEngineeringLabelFilter(e: Event) {
    this.siteEngineeringLabelFilter = (e.target as HTMLInputElement).value;
  }
  @action setSiteEngineeringLabelWorked(e: Event) {
    this.siteEngineeringLabelWorked = (e.target as HTMLInputElement).value;
  }
  @action setSiteEngineeringLabelExploring(e: Event) {
    this.siteEngineeringLabelExploring = (e.target as HTMLInputElement).value;
  }

  // --- Interests Action Handlers ---
  @action
  startAddInterestGroup() {
    this.isAddingInterestGroup = true;
    this.editingInterestGroupId = null;
    this.interestGroupTitle = '';
    this.interestGroupNote = '';
    this.interestGroupWorked = '';
    this.interestGroupExploring = '';
  }

  @action
  startEditInterestGroup(group: InterestGroup) {
    this.editingInterestGroupId = group.id;
    this.isAddingInterestGroup = false;
    this.interestGroupTitle = group.title;
    this.interestGroupNote = group.note;
    this.interestGroupWorked = group.items
      .filter((i) => i.familiarity === 'worked')
      .map((i) => i.name)
      .join(', ');
    this.interestGroupExploring = group.items
      .filter((i) => i.familiarity === 'exploring')
      .map((i) => i.name)
      .join(', ');
  }

  @action
  cancelInterestGroupForm() {
    this.isAddingInterestGroup = false;
    this.editingInterestGroupId = null;
  }

  @action
  saveInterestGroup(e: SubmitEvent) {
    e.preventDefault();
    const workedItems: Interest[] = this.interestGroupWorked
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean)
      .map((name) => ({ name, familiarity: 'worked' as const }));

    const exploringItems: Interest[] = this.interestGroupExploring
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean)
      .map((name) => ({ name, familiarity: 'exploring' as const }));

    const items = [...workedItems, ...exploringItems];

    const groupData: InterestGroup = {
      id: this.editingInterestGroupId || `group-${Date.now()}`,
      title: this.interestGroupTitle || 'Untitled Group',
      note: this.interestGroupNote || '',
      items:
        items.length > 0 ? items : [{ name: 'General', familiarity: 'worked' }],
    };

    if (this.isAddingInterestGroup) {
      this.portfolioData.addInterestGroup(groupData);
      this.statusMessage = `Added technical interest group: "${groupData.title}"`;
    } else if (this.editingInterestGroupId) {
      this.portfolioData.updateInterestGroup(
        this.editingInterestGroupId,
        groupData,
      );
      this.statusMessage = `Updated technical interest group: "${groupData.title}"`;
    }

    this.isAddingInterestGroup = false;
    this.editingInterestGroupId = null;
  }

  @action
  deleteInterestGroup(id: string, title: string) {
    if (
      confirm(`Are you sure you want to delete technical group: "${title}"?`)
    ) {
      this.portfolioData.deleteInterestGroup(id);
      this.statusMessage = `Deleted group: "${title}"`;
    }
  }

  @action setInterestGroupTitle(e: Event) {
    this.interestGroupTitle = (e.target as HTMLInputElement).value;
  }
  @action setInterestGroupNote(e: Event) {
    this.interestGroupNote = (e.target as HTMLTextAreaElement).value;
  }
  @action setInterestGroupWorked(e: Event) {
    this.interestGroupWorked = (e.target as HTMLInputElement).value;
  }
  @action setInterestGroupExploring(e: Event) {
    this.interestGroupExploring = (e.target as HTMLInputElement).value;
  }

  <template>
    <div class="relative z-10 min-h-screen text-[#142220]">
      {{#if this.auth.isAuthenticated}}
        {{! Admin Header }}
        <header class="border-b border-cream/15 bg-header text-cream shadow-sm">
          <div
            class="mx-auto flex max-w-7xl items-center justify-between px-6 py-4"
          >
            <div class="flex items-center gap-4">
              <span
                class="rounded bg-cream/10 px-2 py-0.5 text-xs font-mono tracking-widest uppercase text-cream/75"
              >
                ADMIN DASHBOARD
              </span>
              <span class="font-display text-lg font-bold">
                {{this.portfolioData.site.name}}
              </span>
            </div>

            <div class="flex items-center gap-4">
              <a
                href="/"
                class="text-xs font-mono uppercase tracking-wider text-cream/80 hover:text-white"
              >
                &larr; View Live Site
              </a>
              <div class="flex items-center gap-3">
                {{#if this.auth.userEmail}}
                  <span
                    class="text-xs font-mono text-cream/80 hidden sm:inline"
                  >
                    {{this.auth.userEmail}}
                  </span>
                {{/if}}
                <button
                  type="button"
                  class="cursor-pointer border border-cream/30 bg-cream/10 px-3 py-1.5 text-xs font-mono uppercase tracking-wider text-cream transition-colors hover:bg-cream/20"
                  {{on "click" this.handleSignOut}}
                >
                  Sign Out
                </button>
              </div>
            </div>
          </div>
        </header>

        {{! Navigation Tabs }}
        <nav class="border-b border-[#142220]/10 bg-white/70 backdrop-blur-sm">
          <div class="mx-auto flex max-w-7xl gap-1 px-6">
            <button
              type="button"
              class="cursor-pointer border-b-2 px-5 py-3 text-xs font-mono uppercase tracking-wider transition-colors
                {{if
                  (eq this.activeTab 'projects')
                  'border-[#710508] font-bold text-[#710508]'
                  'border-transparent text-[#475a57] hover:text-[#142220]'
                }}"
              {{on "click" (fn this.setTab "projects")}}
            >
              Projects ({{this.portfolioData.projects.length}})
            </button>
            <button
              type="button"
              class="cursor-pointer border-b-2 px-5 py-3 text-xs font-mono uppercase tracking-wider transition-colors
                {{if
                  (eq this.activeTab 'gallery')
                  'border-[#710508] font-bold text-[#710508]'
                  'border-transparent text-[#475a57] hover:text-[#142220]'
                }}"
              {{on "click" (fn this.setTab "gallery")}}
            >
              Visual Gallery ({{this.portfolioData.frames.length}})
            </button>
            <button
              type="button"
              class="cursor-pointer border-b-2 px-5 py-3 text-xs font-mono uppercase tracking-wider transition-colors
                {{if
                  (eq this.activeTab 'exploring')
                  'border-[#710508] font-bold text-[#710508]'
                  'border-transparent text-[#475a57] hover:text-[#142220]'
                }}"
              {{on "click" (fn this.setTab "exploring")}}
            >
              Exploring Journal ({{this.portfolioData.exploring.length}})
            </button>
            <button
              type="button"
              class="cursor-pointer border-b-2 px-5 py-3 text-xs font-mono uppercase tracking-wider transition-colors
                {{if
                  (eq this.activeTab 'site')
                  'border-[#710508] font-bold text-[#710508]'
                  'border-transparent text-[#475a57] hover:text-[#142220]'
                }}"
              {{on "click" (fn this.setTab "site")}}
            >
              Site Profile
            </button>
            <button
              type="button"
              class="cursor-pointer border-b-2 px-5 py-3 text-xs font-mono uppercase tracking-wider transition-colors
                {{if
                  (eq this.activeTab 'interests')
                  'border-[#710508] font-bold text-[#710508]'
                  'border-transparent text-[#475a57] hover:text-[#142220]'
                }}"
              {{on "click" (fn this.setTab "interests")}}
            >
              Interests ({{this.portfolioData.interests.length}})
            </button>
            <button
              type="button"
              class="cursor-pointer border-b-2 px-5 py-3 text-xs font-mono uppercase tracking-wider transition-colors
                {{if
                  (eq this.activeTab 'export')
                  'border-[#710508] font-bold text-[#710508]'
                  'border-transparent text-[#475a57] hover:text-[#142220]'
                }}"
              {{on "click" (fn this.setTab "export")}}
            >
              Export &amp; Sync
            </button>
          </div>
        </nav>

        {{! Feedback Status Bar }}
        {{#if this.statusMessage}}
          <div class="border-b border-green-800/20 bg-green-900/10 px-6 py-2">
            <div
              class="mx-auto max-w-7xl font-mono text-xs font-semibold text-green-900"
            >
              ✓
              {{this.statusMessage}}
            </div>
          </div>
        {{/if}}

        <div class="mx-auto max-w-7xl p-6">
          {{! TAB 1: PROJECTS }}
          {{#if (eq this.activeTab "projects")}}
            <div>
              <div class="mb-6 flex items-center justify-between">
                <div>
                  <h2 class="font-display text-xl font-medium tracking-tight">
                    Project Work
                  </h2>
                  <p class="mt-1 text-xs text-[#475a57]">
                    Manage catalogued software projects, technical stack, and
                    deep-dive case studies.
                  </p>
                </div>
                <button
                  type="button"
                  class="cursor-pointer bg-[#710508] px-4 py-2 text-xs font-mono tracking-wider uppercase text-[#ece6df] shadow transition-opacity hover:opacity-90"
                  {{on "click" this.startAddProject}}
                >
                  + Add Project
                </button>
              </div>

              {{#if (or this.isAddingProject this.editingProjectId)}}
                <form
                  class="mb-8 border border-[#142220]/20 bg-white/70 p-6 shadow-sm"
                  {{on "submit" this.saveProject}}
                >
                  <h3 class="font-display mb-4 text-base font-bold uppercase">
                    {{if this.isAddingProject "Add New Project" "Edit Project"}}
                  </h3>
                  <div class="grid gap-4 md:grid-cols-2">
                    <div>
                      <label
                        for="proj-title"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Title
                      </label>
                      <input
                        id="proj-title"
                        type="text"
                        required
                        value={{this.projectTitle}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setProjectTitle}}
                      />
                    </div>
                    <div>
                      <label
                        for="proj-plate"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Plate Index (e.g. 01)
                      </label>
                      <input
                        id="proj-plate"
                        type="text"
                        value={{this.projectPlate}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setProjectPlate}}
                      />
                    </div>
                    <div class="md:col-span-2">
                      <label
                        for="proj-summary"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Summary (Card Description)
                      </label>
                      <input
                        id="proj-summary"
                        type="text"
                        required
                        value={{this.projectSummary}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setProjectSummary}}
                      />
                    </div>
                    <div>
                      <label
                        for="proj-status"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Status
                      </label>
                      <select
                        id="proj-status"
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "change" this.setProjectStatus}}
                      >
                        <option
                          value="In development"
                          selected={{eq this.projectStatus "In development"}}
                        >In development</option>
                        <option
                          value="Built"
                          selected={{eq this.projectStatus "Built"}}
                        >Built</option>
                        <option
                          value="Experiment"
                          selected={{eq this.projectStatus "Experiment"}}
                        >Experiment</option>
                      </select>
                    </div>
                    <div>
                      <label
                        for="proj-year"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Year
                      </label>
                      <input
                        id="proj-year"
                        type="text"
                        value={{this.projectYear}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setProjectYear}}
                      />
                    </div>
                    <div>
                      <label
                        for="proj-stack"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Tech Stack (comma separated)
                      </label>
                      <input
                        id="proj-stack"
                        type="text"
                        value={{this.projectStack}}
                        placeholder="Node.js, TypeScript, PostgreSQL"
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setProjectStack}}
                      />
                    </div>
                    <div>
                      <label
                        for="proj-repo"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        GitHub Repo URL (leave empty if private/unreleased)
                      </label>
                      <input
                        id="proj-repo"
                        type="url"
                        value={{this.projectRepo}}
                        placeholder="https://github.com/..."
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setProjectRepo}}
                      />
                    </div>
                    <div>
                      <label
                        for="proj-image-file"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Upload Project Image (From Device)
                      </label>
                      <input
                        id="proj-image-file"
                        type="file"
                        accept="image/*"
                        class="w-full border border-[#142220]/30 bg-white p-1.5 text-xs font-mono cursor-pointer"
                        {{on "change" this.onProjectFileUpload}}
                      />
                    </div>
                    <div>
                      <label
                        for="proj-image"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Or Image Path (e.g. /projects/shot.jpg)
                      </label>
                      <input
                        id="proj-image"
                        type="text"
                        value={{this.projectImage}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setProjectImage}}
                      />
                    </div>
                    {{#if this.projectImage}}
                      <div
                        class="md:col-span-2 flex items-center gap-3 border border-[#142220]/15 bg-white/50 p-2"
                      >
                        <img
                          src={{this.projectImage}}
                          alt="Project visual preview"
                          class="h-12 w-16 object-cover border border-[#142220]/20"
                        />
                        <span class="text-xs font-mono text-[#5f706e] truncate">
                          Image selected &amp; preview loaded
                        </span>
                      </div>
                    {{/if}}
                    <div class="flex items-center pt-5">
                      <label
                        for="proj-featured"
                        class="flex cursor-pointer items-center gap-2 text-xs font-mono uppercase text-[#142220]"
                      >
                        <input
                          id="proj-featured"
                          type="checkbox"
                          checked={{this.projectFeatured}}
                          class="h-4 w-4"
                          {{on "change" this.setProjectFeatured}}
                        />
                        Mark as Featured Project
                      </label>
                    </div>
                  </div>
                  <div class="mt-4">
                    <label
                      for="proj-case-study"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Case Study Paragraphs (separate paragraphs with a blank
                      line)
                    </label>
                    <textarea
                      id="proj-case-study"
                      rows="5"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm font-mono"
                      {{on "input" this.setProjectCaseStudy}}
                    >{{this.projectCaseStudy}}</textarea>
                  </div>
                  <div class="mt-4 flex gap-3">
                    <button
                      type="submit"
                      class="cursor-pointer bg-[#710508] px-5 py-2 text-xs font-mono uppercase text-[#ece6df]"
                    >
                      Save Project
                    </button>
                    <button
                      type="button"
                      class="cursor-pointer border border-[#142220]/30 px-5 py-2 text-xs font-mono uppercase hover:bg-[#142220]/5"
                      {{on "click" this.cancelProjectForm}}
                    >
                      Cancel
                    </button>
                  </div>
                </form>
              {{/if}}

              {{! Projects list }}
              <div class="space-y-4">
                {{#each this.portfolioData.projects as |project|}}
                  <div
                    class="flex items-center justify-between border border-[#142220]/15 bg-white/50 p-4 transition-colors hover:bg-white"
                  >
                    <div>
                      <div class="flex items-center gap-3">
                        <span
                          class="font-mono text-xs font-bold text-[#710508]"
                        >{{project.plate}}</span>
                        <h4 class="font-display font-medium text-base">
                          {{project.title}}
                        </h4>
                        <span
                          class="rounded-full bg-[#142220]/10 px-2 py-0.5 text-[0.625rem] font-mono uppercase"
                        >{{project.status}}</span>
                        {{#if project.featured}}
                          <span
                            class="bg-[#710508] px-2 py-0.5 text-[0.625rem] font-mono text-[#ece6df] uppercase"
                          >Featured</span>
                        {{/if}}
                      </div>
                      <p
                        class="mt-1 max-w-2xl text-xs text-[#475a57]"
                      >{{project.summary}}</p>
                      <div class="mt-2 flex flex-wrap gap-1">
                        {{#each project.stack as |tech|}}
                          <span
                            class="border border-[#142220]/10 bg-white px-1.5 py-0.5 text-[0.625rem] font-mono"
                          >{{tech}}</span>
                        {{/each}}
                      </div>
                    </div>
                    <div class="flex gap-2">
                      <button
                        type="button"
                        class="cursor-pointer border border-[#142220]/20 px-3 py-1.5 text-xs font-mono uppercase hover:bg-[#142220]/10"
                        {{on "click" (fn this.startEditProject project)}}
                      >
                        Edit
                      </button>
                      <button
                        type="button"
                        class="cursor-pointer border border-red-700/30 px-3 py-1.5 text-xs font-mono text-red-800 uppercase hover:bg-red-50"
                        {{on
                          "click"
                          (fn this.deleteProject project.id project.title)
                        }}
                      >
                        Delete
                      </button>
                    </div>
                  </div>
                {{/each}}
              </div>
            </div>
          {{/if}}

          {{! TAB 2: GALLERY }}
          {{#if (eq this.activeTab "gallery")}}
            <div>
              <div class="mb-6 flex items-center justify-between">
                <div>
                  <h2 class="font-display text-xl font-medium tracking-tight">
                    Visual Gallery Frames
                  </h2>
                  <p class="mt-1 text-xs text-[#475a57]">
                    Manage contact sheet frames, shot list captions, categories,
                    and image paths.
                  </p>
                </div>
                <button
                  type="button"
                  class="cursor-pointer bg-[#710508] px-4 py-2 text-xs font-mono tracking-wider uppercase text-[#ece6df] shadow transition-opacity hover:opacity-90"
                  {{on "click" this.startAddFrame}}
                >
                  + Add Shot Frame
                </button>
              </div>

              {{#if (or this.isAddingFrame this.editingFrameId)}}
                <form
                  class="mb-8 border border-[#142220]/20 bg-white/70 p-6 shadow-sm"
                  {{on "submit" this.saveFrame}}
                >
                  <h3 class="font-display mb-4 text-base font-bold uppercase">
                    {{if this.isAddingFrame "Add Photo Shot" "Edit Photo Shot"}}
                  </h3>
                  <div class="grid gap-4 md:grid-cols-2">
                    <div>
                      <label
                        for="frame-num"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Frame Number (e.g. 01)
                      </label>
                      <input
                        id="frame-num"
                        type="text"
                        required
                        value={{this.frameNumber}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setFrameNumber}}
                      />
                    </div>
                    <div>
                      <label
                        for="frame-caption"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Shot Caption
                      </label>
                      <input
                        id="frame-caption"
                        type="text"
                        required
                        value={{this.frameCaption}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setFrameCaption}}
                      />
                    </div>
                    <div>
                      <label
                        for="frame-cat"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Category
                      </label>
                      <select
                        id="frame-cat"
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "change" this.setFrameCategory}}
                      >
                        {{#each this.categoryOptions as |cat|}}
                          <option
                            value={{cat}}
                            selected={{eq this.frameCategory cat}}
                          >{{cat}}</option>
                        {{/each}}
                      </select>
                    </div>
                    <div>
                      <label
                        for="frame-aspect"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Aspect Ratio
                      </label>
                      <select
                        id="frame-aspect"
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "change" this.setFrameAspect}}
                      >
                        {{#each this.aspectOptions as |asp|}}
                          <option
                            value={{asp}}
                            selected={{eq this.frameAspect asp}}
                          >{{asp}}</option>
                        {{/each}}
                      </select>
                    </div>
                    <div>
                      <label
                        for="frame-image-file"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Upload Photo File (From Device)
                      </label>
                      <input
                        id="frame-image-file"
                        type="file"
                        accept="image/*"
                        class="w-full border border-[#142220]/30 bg-white p-1.5 text-xs font-mono cursor-pointer"
                        {{on "change" this.onFrameFileUpload}}
                      />
                    </div>
                    <div>
                      <label
                        for="frame-src"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Or Image Source (/public/visuals/...)
                      </label>
                      <input
                        id="frame-src"
                        type="text"
                        placeholder="/visuals/frame-01.jpg"
                        value={{this.frameSrc}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setFrameSrc}}
                      />
                    </div>
                    {{#if this.frameSrc}}
                      <div
                        class="md:col-span-2 flex items-center gap-3 border border-[#142220]/15 bg-white/50 p-2"
                      >
                        <img
                          src={{this.frameSrc}}
                          alt="Frame visual preview"
                          class="h-16 w-16 object-cover border border-[#142220]/20"
                        />
                        <span class="text-xs font-mono text-[#5f706e] truncate">
                          Photo selected &amp; preview loaded
                        </span>
                      </div>
                    {{/if}}
                    <div>
                      <label
                        for="frame-alt"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Alt Text (Required when image is added)
                      </label>
                      <input
                        id="frame-alt"
                        type="text"
                        value={{this.frameAlt}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setFrameAlt}}
                      />
                    </div>
                  </div>
                  <div class="mt-4 flex gap-3">
                    <button
                      type="submit"
                      class="cursor-pointer bg-[#710508] px-5 py-2 text-xs font-mono uppercase text-[#ece6df]"
                    >
                      Save Shot
                    </button>
                    <button
                      type="button"
                      class="cursor-pointer border border-[#142220]/30 px-5 py-2 text-xs font-mono uppercase hover:bg-[#142220]/5"
                      {{on "click" this.cancelFrameForm}}
                    >
                      Cancel
                    </button>
                  </div>
                </form>
              {{/if}}

              <div class="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
                {{#each this.portfolioData.frames as |frame|}}
                  <div
                    class="flex flex-col justify-between border border-[#142220]/15 bg-white/50 p-4 transition-colors hover:bg-white"
                  >
                    <div>
                      <div class="flex items-center justify-between">
                        <span
                          class="font-mono text-xs font-bold text-[#710508]"
                        >{{frame.frame}}</span>
                        <span
                          class="rounded bg-[#142220]/10 px-2 py-0.5 text-[0.625rem] font-mono uppercase"
                        >{{frame.category}}</span>
                      </div>
                      <h4 class="font-display mt-2 font-medium text-sm">
                        {{frame.caption}}
                      </h4>
                      <p class="mt-1 text-[0.6875rem] text-[#475a57]">
                        Aspect:
                        {{frame.aspect}}
                        &bull;
                        {{if frame.src frame.src "Empty placeholder"}}
                      </p>
                    </div>
                    <div
                      class="mt-4 flex gap-2 border-t border-[#142220]/10 pt-2"
                    >
                      <button
                        type="button"
                        class="cursor-pointer border border-[#142220]/20 px-2.5 py-1 text-xs font-mono uppercase hover:bg-[#142220]/10"
                        {{on "click" (fn this.startEditFrame frame)}}
                      >
                        Edit
                      </button>
                      <button
                        type="button"
                        class="cursor-pointer border border-red-700/30 px-2.5 py-1 text-xs font-mono text-red-800 uppercase hover:bg-red-50"
                        {{on
                          "click"
                          (fn this.deleteFrame frame.id frame.caption)
                        }}
                      >
                        Delete
                      </button>
                    </div>
                  </div>
                {{/each}}
              </div>
            </div>
          {{/if}}

          {{! TAB 3: EXPLORING }}
          {{#if (eq this.activeTab "exploring")}}
            <div>
              <div class="mb-6 flex items-center justify-between">
                <div>
                  <h2 class="font-display text-xl font-medium tracking-tight">
                    Currently Exploring Log
                  </h2>
                  <p class="mt-1 text-xs text-[#475a57]">
                    Technical questions, distributed systems, and backend topics
                    actively explored.
                  </p>
                </div>
                <button
                  type="button"
                  class="cursor-pointer bg-[#710508] px-4 py-2 text-xs font-mono tracking-wider uppercase text-[#ece6df] shadow transition-opacity hover:opacity-90"
                  {{on "click" this.startAddExploring}}
                >
                  + Add Journal Item
                </button>
              </div>

              {{#if (or this.isAddingExploring this.editingExploringIndex)}}
                <form
                  class="mb-8 border border-[#142220]/20 bg-white/70 p-6 shadow-sm"
                  {{on "submit" this.saveExploring}}
                >
                  <h3 class="font-display mb-4 text-base font-bold uppercase">
                    {{if this.isAddingExploring "Add Entry" "Edit Entry"}}
                  </h3>
                  <div>
                    <label
                      for="exp-topic"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Topic
                    </label>
                    <input
                      id="exp-topic"
                      type="text"
                      required
                      value={{this.exploringTopic}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setExploringTopic}}
                    />
                  </div>
                  <div class="mt-4">
                    <label
                      for="exp-note"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Journal Note
                    </label>
                    <textarea
                      id="exp-note"
                      rows="3"
                      required
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setExploringNote}}
                    >{{this.exploringNote}}</textarea>
                  </div>
                  <div class="mt-4 flex gap-3">
                    <button
                      type="submit"
                      class="cursor-pointer bg-[#710508] px-5 py-2 text-xs font-mono uppercase text-[#ece6df]"
                    >
                      Save Entry
                    </button>
                    <button
                      type="button"
                      class="cursor-pointer border border-[#142220]/30 px-5 py-2 text-xs font-mono uppercase hover:bg-[#142220]/5"
                      {{on "click" this.cancelExploringForm}}
                    >
                      Cancel
                    </button>
                  </div>
                </form>
              {{/if}}

              <div class="space-y-3">
                {{#each this.portfolioData.exploring as |item idx|}}
                  <div
                    class="flex items-center justify-between border border-[#142220]/15 bg-white/50 p-4 transition-colors hover:bg-white"
                  >
                    <div>
                      <h4 class="font-display font-medium text-base">
                        {{item.topic}}
                      </h4>
                      <p
                        class="mt-1 max-w-2xl text-xs text-[#475a57]"
                      >{{item.note}}</p>
                    </div>
                    <div class="flex gap-2">
                      <button
                        type="button"
                        class="cursor-pointer border border-[#142220]/20 px-3 py-1.5 text-xs font-mono uppercase hover:bg-[#142220]/10"
                        {{on "click" (fn this.startEditExploring item idx)}}
                      >
                        Edit
                      </button>
                      <button
                        type="button"
                        class="cursor-pointer border border-red-700/30 px-3 py-1.5 text-xs font-mono text-red-800 uppercase hover:bg-red-50"
                        {{on "click" (fn this.deleteExploring idx item.topic)}}
                      >
                        Delete
                      </button>
                    </div>
                  </div>
                {{/each}}
              </div>
            </div>
          {{/if}}

          {{! TAB 4: SITE PROFILE }}
          {{#if (eq this.activeTab "site")}}
            <div>
              <div class="mb-6">
                <h2 class="font-display text-xl font-medium tracking-tight">
                  Site Profile &amp; Metadata
                </h2>
                <p class="mt-1 text-xs text-[#475a57]">
                  Edit high-level headlines, bio statements, availability
                  status, and social profile links.
                </p>
              </div>

              <form
                class="border border-[#142220]/20 bg-white/70 p-6 shadow-sm"
                {{on "submit" this.saveSiteProfile}}
              >
                <div class="grid gap-4 md:grid-cols-2">
                  <div>
                    <label
                      for="site-name"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Full Name
                    </label>
                    <input
                      id="site-name"
                      type="text"
                      value={{this.siteName}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteName}}
                    />
                  </div>
                  <div>
                    <label
                      for="site-role"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Role Title
                    </label>
                    <input
                      id="site-role"
                      type="text"
                      value={{this.siteRole}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteRole}}
                    />
                  </div>
                  <div>
                    <label
                      for="site-tech-head"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Headline (Technical)
                    </label>
                    <input
                      id="site-tech-head"
                      type="text"
                      value={{this.siteHeadlineTechnical}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteHeadlineTechnical}}
                    />
                  </div>
                  <div>
                    <label
                      for="site-cin-head"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Headline (Cinematic)
                    </label>
                    <input
                      id="site-cin-head"
                      type="text"
                      value={{this.siteHeadlineCinematic}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteHeadlineCinematic}}
                    />
                  </div>
                  <div class="md:col-span-2">
                    <label
                      for="site-statement"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Bio Statement
                    </label>
                    <textarea
                      id="site-statement"
                      rows="2"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteStatement}}
                    >{{this.siteStatement}}</textarea>
                  </div>
                  <div>
                    <label
                      for="site-avail"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Availability Status
                    </label>
                    <input
                      id="site-avail"
                      type="text"
                      value={{this.siteAvailability}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteAvailability}}
                    />
                  </div>
                  <div>
                    <label
                      for="site-email"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Contact Email
                    </label>
                    <input
                      id="site-email"
                      type="email"
                      value={{this.siteEmail}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteEmail}}
                    />
                  </div>
                  <div>
                    <label
                      for="site-github"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      GitHub URL
                    </label>
                    <input
                      id="site-github"
                      type="url"
                      value={{this.siteGithub}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteGithub}}
                    />
                  </div>
                  <div>
                    <label
                      for="site-linkedin"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      LinkedIn URL
                    </label>
                    <input
                      id="site-linkedin"
                      type="url"
                      value={{this.siteLinkedin}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteLinkedin}}
                    />
                  </div>

                  {{! SECTION 01 EDITORIAL ABOUT & HTML CONTROLS }}
                  <div
                    class="md:col-span-2 mt-6 border-t border-[#142220]/20 pt-5"
                  >
                    <div
                      class="flex flex-wrap items-center justify-between gap-2 mb-3"
                    >
                      <div>
                        <h3
                          class="font-display text-lg font-bold text-[#142220]"
                        >
                          Section 01: Editorial Scrapbook &amp; Direct HTML
                          Editing
                        </h3>
                        <p class="text-xs text-[#5f706e]">
                          Alter the text, story narrative, experience timeline,
                          and tech stack directly. You can include HTML tags
                          like &lt;strong&gt;, &lt;span class="..."&gt;,
                          &lt;p&gt;, &lt;a&gt;, &lt;br/&gt; without code
                          changes.
                        </p>
                      </div>
                      <span
                        class="rounded bg-[#710508]/10 px-2.5 py-1 font-mono text-[11px] font-bold text-[#710508]"
                      >
                        HTML SAFE ENABLED
                      </span>
                    </div>
                  </div>

                  <div>
                    <label
                      for="site-about-greeting"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      About Greeting / Headline (HTML supported)
                    </label>
                    <input
                      id="site-about-greeting"
                      type="text"
                      value={{this.siteAboutGreeting}}
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm font-mono"
                      {{on "input" this.setSiteAboutGreeting}}
                    />
                  </div>

                  <div>
                    <label
                      for="site-about-portrait"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Cutout Portrait Image URL
                    </label>
                    <input
                      id="site-about-portrait"
                      type="text"
                      value={{this.siteAboutPortraitSrc}}
                      placeholder="/visuals/dharanish-about.jpg"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm font-mono"
                      {{on "input" this.setSiteAboutPortraitSrc}}
                    />
                    <div class="mt-2">
                      <label
                        for="site-about-portrait-file"
                        class="mb-1 block text-[11px] font-mono text-[#5f706e]"
                      >
                        Upload Portrait to Supabase Storage (/portrait)
                      </label>
                      <input
                        id="site-about-portrait-file"
                        type="file"
                        accept="image/*"
                        class="w-full text-xs font-mono text-[#142220] file:mr-3 file:py-1.5 file:px-3 file:border-0 file:text-xs file:font-semibold file:bg-[#142220] file:text-[#faf6ee] hover:file:bg-[#28403c] cursor-pointer"
                        {{on "change" this.onAboutPortraitUpload}}
                      />
                    </div>
                  </div>

                  <div class="md:col-span-2">
                    <label
                      for="site-about-story"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Bio Narrative Story (HTML supported - &lt;p&gt;,
                      &lt;strong&gt;, &lt;span&gt;)
                    </label>
                    <textarea
                      id="site-about-story"
                      rows="5"
                      class="w-full border border-[#142220]/30 bg-white p-2.5 font-mono text-xs leading-relaxed"
                      {{on "input" this.setSiteAboutStory}}
                    >{{this.siteAboutStory}}</textarea>
                  </div>

                  <div class="md:col-span-2">
                    <label
                      for="site-about-experience"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Experience Timeline HTML (HTML supported - dates, roles,
                      summaries)
                    </label>
                    <textarea
                      id="site-about-experience"
                      rows="7"
                      class="w-full border border-[#142220]/30 bg-white p-2.5 font-mono text-xs leading-relaxed"
                      {{on "input" this.setSiteAboutExperience}}
                    >{{this.siteAboutExperience}}</textarea>
                  </div>

                  <div>
                    <label
                      for="site-about-studies"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Studies &amp; Degree (HTML supported)
                    </label>
                    <textarea
                      id="site-about-studies"
                      rows="2"
                      class="w-full border border-[#142220]/30 bg-white p-2 font-mono text-xs"
                      {{on "input" this.setSiteAboutStudies}}
                    >{{this.siteAboutStudies}}</textarea>
                  </div>

                  <div>
                    <label
                      for="site-about-focus"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Focus Areas List (HTML supported - &lt;li&gt; items)
                    </label>
                    <textarea
                      id="site-about-focus"
                      rows="4"
                      class="w-full border border-[#142220]/30 bg-white p-2 font-mono text-xs"
                      {{on "input" this.setSiteAboutFocus}}
                    >{{this.siteAboutFocus}}</textarea>
                  </div>

                  <div class="md:col-span-2">
                    <label
                      for="site-about-tools"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Toolkit Tech Stack (Comma-separated tags)
                    </label>
                    <input
                      id="site-about-tools"
                      type="text"
                      value={{this.siteAboutTools}}
                      placeholder="Go, Rust, TypeScript, Node.js, PostgreSQL, Docker, Linux, Solidity, Git, Premiere"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteAboutTools}}
                    />
                  </div>

                  {{! SECTION 06 (CONTACT) CONTROLS }}
                  <div
                    class="md:col-span-2 mt-6 border-t border-[#142220]/20 pt-5"
                  >
                    <h3
                      class="font-display text-lg font-bold text-[#142220] mb-1"
                    >
                      Section 06: Contact Section Details
                    </h3>
                    <p class="text-xs text-[#5f706e] mb-3">
                      Alter the prominent concluding headline and description
                      text of the Contact section.
                    </p>
                  </div>

                  <div class="md:col-span-2">
                    <label
                      for="site-contact-heading"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Contact Heading
                    </label>
                    <input
                      id="site-contact-heading"
                      type="text"
                      value={{this.siteContactHeading}}
                      placeholder="Have something interesting to build?"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteContactHeading}}
                    />
                  </div>

                  <div class="md:col-span-2">
                    <label
                      for="site-contact-note"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Contact Note / Narrative
                    </label>
                    <textarea
                      id="site-contact-note"
                      rows="3"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteContactNote}}
                    >{{this.siteContactNote}}</textarea>
                  </div>

                  <div
                    class="md:col-span-2 mt-4 border-t border-[#142220]/20 pt-4"
                  >
                    <label
                      for="site-resume-url"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Resume / CV Document URL
                    </label>
                    <input
                      id="site-resume-url"
                      type="text"
                      value={{this.siteResumeUrl}}
                      placeholder="https://... or /resume.pdf"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm font-mono"
                      {{on "input" this.setSiteResumeUrl}}
                    />
                    <div class="mt-2">
                      <label
                        for="site-resume-file"
                        class="mb-1 block text-[11px] font-mono text-[#5f706e]"
                      >
                        Upload Resume to Supabase Storage (/documents)
                      </label>
                      <input
                        id="site-resume-file"
                        type="file"
                        accept=".pdf,.doc,.docx"
                        class="w-full text-xs font-mono text-[#142220] file:mr-3 file:py-1.5 file:px-3 file:border-0 file:text-xs file:font-semibold file:bg-[#142220] file:text-[#faf6ee] hover:file:bg-[#28403c] cursor-pointer"
                        {{on "change" this.onResumeFileUpload}}
                      />
                    </div>
                  </div>
                </div>
                <div class="mt-6 flex justify-between">
                  <button
                    type="submit"
                    class="cursor-pointer bg-[#710508] px-6 py-2.5 text-xs font-mono uppercase text-[#ece6df] shadow hover:opacity-90"
                  >
                    Save Site Details
                  </button>
                  <button
                    type="button"
                    class="cursor-pointer border border-red-700/40 px-4 py-2 text-xs font-mono text-red-800 uppercase hover:bg-red-50"
                    {{on "click" this.resetAll}}
                  >
                    Reset All to Defaults
                  </button>
                </div>
              </form>
            </div>
          {{/if}}

          {{! TAB 5: TECHNICAL INTERESTS & ENGINEERING }}
          {{#if (eq this.activeTab "interests")}}
            <div>
              <div
                class="mb-6 flex flex-wrap items-center justify-between gap-4"
              >
                <div>
                  <h2
                    class="font-display text-2xl font-bold tracking-tight text-[#142220]"
                  >
                    Engineering &amp; Technical Interests
                  </h2>
                  <p class="text-xs text-[#5f706e]">
                    Section 02: Manage technical interest groups and separate
                    hands-on experience ("built with this") from active research
                    ("currently learning").
                  </p>
                </div>
                {{#unless
                  (or this.isAddingInterestGroup this.editingInterestGroupId)
                }}
                  <button
                    type="button"
                    class="cursor-pointer bg-[#710508] px-4 py-2 font-mono text-xs uppercase text-[#ece6df] shadow hover:opacity-90"
                    {{on "click" this.startAddInterestGroup}}
                  >
                    + Add Interest Group
                  </button>
                {{/unless}}
              </div>

              {{! Section 02 Header & Filter Button Labels Card }}
              <div
                class="mb-8 border border-[#142220]/20 bg-white/70 p-5 shadow-xs"
              >
                <div
                  class="flex items-center justify-between mb-4 border-b border-[#142220]/10 pb-3"
                >
                  <div>
                    <h3 class="font-display text-base font-bold text-[#142220]">
                      Section 02: Heading &amp; Filter Button Labels
                    </h3>
                    <p class="text-xs text-[#5f706e]">
                      Customize the Section 02 title, lede subtitle, and the
                      labels on the interactive filter buttons.
                    </p>
                  </div>
                  <button
                    type="button"
                    class="cursor-pointer bg-[#710508] px-4 py-1.5 font-mono text-xs uppercase text-[#ece6df] shadow hover:opacity-90"
                    {{on "click" this.saveSiteProfile}}
                  >
                    Save Labels
                  </button>
                </div>

                <div class="grid gap-4 sm:grid-cols-2">
                  <div>
                    <label
                      for="site-eng-heading"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Section Heading
                    </label>
                    <input
                      id="site-eng-heading"
                      type="text"
                      value={{this.siteEngineeringHeading}}
                      placeholder="Things I explore."
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteEngineeringHeading}}
                    />
                  </div>

                  <div>
                    <label
                      for="site-eng-filter-label"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Filter Bar Prefix Text
                    </label>
                    <input
                      id="site-eng-filter-label"
                      type="text"
                      value={{this.siteEngineeringLabelFilter}}
                      placeholder="Filter list"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteEngineeringLabelFilter}}
                    />
                  </div>

                  <div>
                    <label
                      for="site-eng-label-worked"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Button 1 Label &bull; Hands-on
                    </label>
                    <input
                      id="site-eng-label-worked"
                      type="text"
                      value={{this.siteEngineeringLabelWorked}}
                      placeholder="built with this"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteEngineeringLabelWorked}}
                    />
                  </div>

                  <div>
                    <label
                      for="site-eng-label-exploring"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Button 2 Label &bull; Researching
                    </label>
                    <input
                      id="site-eng-label-exploring"
                      type="text"
                      value={{this.siteEngineeringLabelExploring}}
                      placeholder="currently learning"
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteEngineeringLabelExploring}}
                    />
                  </div>

                  <div class="sm:col-span-2">
                    <label
                      for="site-eng-lede"
                      class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                    >
                      Section Subtitle / Lede
                    </label>
                    <textarea
                      id="site-eng-lede"
                      rows="2"
                      placeholder="A map of where my attention goes, not a claim to have finished any of it."
                      class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                      {{on "input" this.setSiteEngineeringLede}}
                    >{{this.siteEngineeringLede}}</textarea>
                  </div>
                </div>
              </div>

              {{! Interest Group Add/Edit Form }}
              {{#if
                (or this.isAddingInterestGroup this.editingInterestGroupId)
              }}
                <div
                  class="mb-8 border border-[#142220]/25 bg-white p-6 shadow-md"
                >
                  <h3
                    class="font-display mb-4 text-lg font-bold text-[#142220]"
                  >
                    {{if
                      this.isAddingInterestGroup
                      "Add Technical Group"
                      "Edit Technical Group"
                    }}
                  </h3>
                  <form
                    {{on "submit" this.saveInterestGroup}}
                    class="space-y-4"
                  >
                    <div>
                      <label
                        for="interest-group-title"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Group Title
                      </label>
                      <input
                        id="interest-group-title"
                        type="text"
                        required
                        placeholder="e.g. Distributed Systems &amp; Consensus"
                        value={{this.interestGroupTitle}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setInterestGroupTitle}}
                      />
                    </div>

                    <div>
                      <label
                        for="interest-group-note"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Context Note / Description
                      </label>
                      <textarea
                        id="interest-group-note"
                        rows="2"
                        placeholder="Where most of my build time goes — APIs, data models..."
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setInterestGroupNote}}
                      >{{this.interestGroupNote}}</textarea>
                    </div>

                    <div>
                      <label
                        for="interest-group-worked"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Hands-on Skills &bull; "Built with this"
                        (Comma-separated)
                      </label>
                      <input
                        id="interest-group-worked"
                        type="text"
                        placeholder="Node.js, TypeScript, PostgreSQL, APIs"
                        value={{this.interestGroupWorked}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setInterestGroupWorked}}
                      />
                    </div>

                    <div>
                      <label
                        for="interest-group-exploring"
                        class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                      >
                        Active Research &bull; "Currently learning"
                        (Comma-separated)
                      </label>
                      <input
                        id="interest-group-exploring"
                        type="text"
                        placeholder="Redis, Go, Distributed Systems, System Design"
                        value={{this.interestGroupExploring}}
                        class="w-full border border-[#142220]/30 bg-white p-2 text-sm"
                        {{on "input" this.setInterestGroupExploring}}
                      />
                    </div>

                    <div class="flex items-center gap-3 pt-2">
                      <button
                        type="submit"
                        class="cursor-pointer bg-[#710508] px-5 py-2 text-xs font-mono uppercase text-[#ece6df] shadow hover:opacity-90"
                      >
                        Save Group
                      </button>
                      <button
                        type="button"
                        class="cursor-pointer border border-[#142220]/30 px-4 py-2 text-xs font-mono uppercase text-[#142220] hover:bg-[#142220]/5"
                        {{on "click" this.cancelInterestGroupForm}}
                      >
                        Cancel
                      </button>
                    </div>
                  </form>
                </div>
              {{/if}}

              {{! Interest Groups List }}
              <div class="grid gap-4 sm:grid-cols-2">
                {{#each this.portfolioData.interests as |group|}}
                  <div
                    class="flex flex-col justify-between border border-[#142220]/20 bg-white p-5 shadow-xs"
                  >
                    <div>
                      <div
                        class="flex items-start justify-between gap-3 border-b border-[#142220]/10 pb-3"
                      >
                        <div>
                          <h4
                            class="font-display text-base font-bold text-[#142220]"
                          >
                            {{group.title}}
                          </h4>
                          <p class="mt-1 text-xs text-[#5f706e] line-clamp-2">
                            {{group.note}}
                          </p>
                        </div>
                      </div>

                      <div class="mt-4 space-y-3">
                        <div class="flex flex-wrap gap-1.5">
                          {{#each group.items as |item|}}
                            <span
                              class="rounded px-2 py-0.5 font-mono text-[11px]
                                {{if
                                  (eq item.familiarity 'worked')
                                  'bg-[#142220] text-[#ece6df] font-medium'
                                  'bg-[#142220]/10 text-[#475a57]'
                                }}"
                            >
                              {{item.name}}
                              <span class="text-[9px] opacity-60">
                                ({{item.familiarity}})
                              </span>
                            </span>
                          {{/each}}
                        </div>
                      </div>
                    </div>

                    <div
                      class="mt-5 flex items-center justify-end gap-2 border-t border-[#142220]/10 pt-3"
                    >
                      <button
                        type="button"
                        class="cursor-pointer border border-[#142220]/30 px-3 py-1 text-xs font-mono uppercase hover:bg-[#142220]/5"
                        {{on "click" (fn this.startEditInterestGroup group)}}
                      >
                        Edit
                      </button>
                      <button
                        type="button"
                        class="cursor-pointer border border-red-700/30 px-3 py-1 text-xs font-mono text-red-800 uppercase hover:bg-red-50"
                        {{on
                          "click"
                          (fn this.deleteInterestGroup group.id group.title)
                        }}
                      >
                        Delete
                      </button>
                    </div>
                  </div>
                {{/each}}
              </div>
            </div>
          {{/if}}

          {{! TAB 5: EXPORT & SYNC }}
          {{#if (eq this.activeTab "export")}}
            <div class="border border-[#142220]/20 bg-white/70 p-6 shadow-sm">
              <h2 class="font-display mb-2 text-xl font-medium tracking-tight">
                Export &amp; Git Sync
              </h2>
              <p class="mb-6 text-sm text-[#475a57]">
                Your changes are automatically active in your browser through
                reactive state and LocalStorage. You can export your data JSON
                to commit it to the repository or copy it:
              </p>
              <div class="mb-6 flex flex-wrap gap-3">
                <button
                  type="button"
                  class="cursor-pointer bg-[#710508] px-5 py-2.5 text-xs font-mono uppercase text-[#ece6df] shadow hover:opacity-90"
                  {{on "click" this.downloadJson}}
                >
                  Download Data JSON (.json)
                </button>
                <button
                  type="button"
                  class="cursor-pointer border border-[#142220]/30 bg-white px-5 py-2.5 text-xs font-mono uppercase hover:bg-[#142220]/5"
                  {{on "click" this.copyJson}}
                >
                  Copy JSON to Clipboard
                </button>
                {{#if this.supabase.isConfigured}}
                  <button
                    type="button"
                    class="cursor-pointer bg-[#0f3d3a] px-5 py-2.5 text-xs font-mono uppercase text-[#ece6df] shadow hover:opacity-90"
                    {{on "click" this.syncAllToSupabase}}
                  >
                    Sync All to Supabase Cloud &uarr;
                  </button>
                {{/if}}
              </div>

              <div class="mt-4">
                <label
                  for="raw-data-json"
                  class="mb-1 block text-xs font-mono uppercase text-[#475a57]"
                >
                  Live Data Payload
                </label>
                <textarea
                  id="raw-data-json"
                  readonly
                  rows="14"
                  class="w-full border border-[#142220]/15 bg-[#142220] p-4 text-xs font-mono text-[#ece6df]"
                >{{this.exportJsonString}}</textarea>
              </div>
            </div>
          {{/if}}
        </div>
      {{else}}
        {{! Custom Auth Admin Login Screen - Single Elegant Card }}
        <div class="flex min-h-screen flex-col items-center justify-center p-6">
          <div
            data-admin-login
            class="w-full max-w-md border border-[#142220]/20 bg-white p-8 shadow-xl"
          >
            <div
              class="mb-6 flex items-center justify-between border-b border-[#142220]/15 pb-4"
            >
              <span
                class="font-mono text-xs uppercase tracking-widest text-[#475a57]"
              >
                00 // SECURITY ACCESS
              </span>
              <span class="font-mono text-xs font-bold text-[#710508]">
                PORTFOLIO
              </span>
            </div>

            <h1
              class="font-display mb-1 text-2xl font-bold tracking-tight text-[#142220]"
            >
              Admin Console
            </h1>
            <p class="mb-6 text-xs text-[#475a57]">
              Authenticate with your administrator credentials to manage
              portfolio content and visual archives.
            </p>

            {{#if this.auth.errorMessage}}
              <div
                class="mb-5 border border-red-800/30 bg-red-50 p-3 text-xs font-mono text-red-900"
              >
                <div class="flex items-start gap-2">
                  <span class="font-bold text-red-700">[!]</span>
                  <span>{{this.auth.errorMessage}}</span>
                </div>
              </div>
            {{/if}}

            <form {{on "submit" this.handleLogin}} class="space-y-4">
              <div>
                <label
                  for="admin-email"
                  class="mb-1 block text-xs font-mono uppercase tracking-wider text-[#475a57]"
                >
                  Email Address
                </label>
                <input
                  id="admin-email"
                  type="email"
                  required
                  autocomplete="username"
                  placeholder="admin@example.com"
                  value={{this.loginEmail}}
                  class="w-full border border-[#142220]/30 bg-white p-2.5 text-sm font-mono text-[#142220] transition-colors focus:border-[#710508] focus:outline-none"
                  {{on "input" this.setLoginEmail}}
                />
              </div>

              <div>
                <div class="mb-1 flex items-center justify-between">
                  <label
                    for="admin-password"
                    class="block text-xs font-mono uppercase tracking-wider text-[#475a57]"
                  >
                    Password
                  </label>
                  <button
                    type="button"
                    class="cursor-pointer text-[11px] font-mono uppercase text-[#710508] hover:underline"
                    {{on "click" this.toggleShowPassword}}
                  >
                    {{if this.showPassword "Hide" "Show"}}
                  </button>
                </div>
                <input
                  id="admin-password"
                  type={{if this.showPassword "text" "password"}}
                  required
                  autocomplete="current-password"
                  placeholder="••••••••••••"
                  value={{this.loginPassword}}
                  class="w-full border border-[#142220]/30 bg-white p-2.5 text-sm font-mono text-[#142220] transition-colors focus:border-[#710508] focus:outline-none"
                  {{on "input" this.setLoginPassword}}
                />
              </div>

              <div class="flex items-center gap-2 pt-1">
                <input
                  id="remember-session"
                  type="checkbox"
                  checked={{this.rememberSession}}
                  class="h-4 w-4 rounded-none accent-[#710508]"
                  {{on "change" this.setRememberSession}}
                />
                <label
                  for="remember-session"
                  class="cursor-pointer text-xs font-mono text-[#475a57] select-none"
                >
                  Keep me signed in
                </label>
              </div>

              <button
                type="submit"
                disabled={{this.auth.isLoading}}
                class="mt-2 flex w-full cursor-pointer items-center justify-center gap-2 bg-[#710508] py-3 text-xs font-mono uppercase tracking-wider text-cream shadow transition-opacity hover:opacity-95 disabled:opacity-50"
              >
                {{#if this.auth.isLoading}}
                  <span>Authenticating...</span>
                {{else}}
                  <span>Sign In &rarr;</span>
                {{/if}}
              </button>
            </form>

            <div class="mt-6 border-t border-[#142220]/10 pt-4 text-center">
              <a
                href="/"
                class="text-xs font-mono text-[#475a57] transition-colors hover:text-[#142220]"
              >
                &larr; Return to Portfolio
              </a>
            </div>
          </div>
        </div>
      {{/if}}
    </div>
  </template>
}
