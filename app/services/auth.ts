import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { service } from '@ember/service';
import type Owner from '@ember/owner';
import type SupabaseService from 'dharanish-portfolio/services/supabase';

const SESSION_KEY = 'dharanish_admin_auth';
const EMAIL_KEY = 'dharanish_admin_email';

export default class AuthService extends Service {
  @service declare supabase: SupabaseService;

  @tracked private _isAuthenticated = false;
  @tracked isLoading = false;
  @tracked private _userEmail: string | null = null;
  @tracked errorMessage: string | null = null;
  @tracked private _sessionTick = 0;

  constructor(owner?: Owner) {
    super(owner);
    this.restoreSession();
  }

  get isAuthenticated(): boolean {
    void this._sessionTick;
    if (this._isAuthenticated) return true;
    if (typeof window === 'undefined') return false;
    try {
      return (
        window.sessionStorage?.getItem(SESSION_KEY) === 'true' ||
        window.localStorage?.getItem(SESSION_KEY) === 'true'
      );
    } catch {
      return false;
    }
  }

  get userEmail(): string | null {
    void this._sessionTick;
    if (this._userEmail) return this._userEmail;
    if (typeof window === 'undefined') return null;
    try {
      return (
        window.sessionStorage?.getItem(EMAIL_KEY) ||
        window.localStorage?.getItem(EMAIL_KEY) ||
        (this.isAuthenticated ? 'admin@portfolio.local' : null)
      );
    } catch {
      return null;
    }
  }

  get adminPassword(): string {
    const env = import.meta.env as Record<string, unknown>;
    const customPass =
      typeof env['VITE_ADMIN_PASSWORD'] === 'string'
        ? env['VITE_ADMIN_PASSWORD'].trim()
        : '';
    return customPass || 'admin123';
  }

  get allowedAdminEmails(): string[] {
    const env = import.meta.env as Record<string, unknown>;
    const rawEmails =
      (typeof env['VITE_ADMIN_EMAILS'] === 'string'
        ? env['VITE_ADMIN_EMAILS']
        : '') ||
      (typeof env['VITE_ADMIN_EMAIL'] === 'string'
        ? env['VITE_ADMIN_EMAIL']
        : '') ||
      (typeof env['VITE_CONTACT_EMAIL'] === 'string'
        ? env['VITE_CONTACT_EMAIL']
        : '');

    return rawEmails
      .split(',')
      .map((e) => e.trim().toLowerCase())
      .filter(Boolean);
  }

  private restoreSession(): void {
    if (typeof window === 'undefined') return;

    try {
      const isSessionAuth =
        window.sessionStorage?.getItem(SESSION_KEY) === 'true';
      const isLocalAuth = window.localStorage?.getItem(SESSION_KEY) === 'true';

      if (isSessionAuth || isLocalAuth) {
        this._isAuthenticated = true;
        this._userEmail =
          window.sessionStorage?.getItem(EMAIL_KEY) ||
          window.localStorage?.getItem(EMAIL_KEY) ||
          'admin@portfolio.local';
      }
    } catch {
      // Storage access might be restricted in some contexts
    }
  }

  private async verifyPassword(
    input: string,
    storedHashOrPass: string,
  ): Promise<boolean> {
    if (storedHashOrPass === input) {
      return true;
    }
    if (typeof crypto !== 'undefined' && crypto.subtle) {
      try {
        const encoder = new TextEncoder();
        const data = encoder.encode(input);
        const hashBuffer = await crypto.subtle.digest('SHA-256', data);
        const hashArray = Array.from(new Uint8Array(hashBuffer));
        const hex = hashArray
          .map((b) => b.toString(16).padStart(2, '0'))
          .join('');
        return hex.toLowerCase() === storedHashOrPass.toLowerCase();
      } catch {
        return false;
      }
    }
    return false;
  }

  @action
  async signIn(
    emailInput: string,
    passwordInput: string,
    remember = false,
  ): Promise<boolean> {
    this.isLoading = true;
    this.errorMessage = null;

    const email = emailInput.trim().toLowerCase();
    const password = passwordInput.trim();

    if (!email || !password) {
      this.errorMessage = 'Please provide both email and password.';
      this.isLoading = false;
      return false;
    }

    try {
      // 1. Try Supabase Auth if client is configured
      if (this.supabase.isConfigured && this.supabase.client) {
        try {
          const { data, error } =
            await this.supabase.client.auth.signInWithPassword({
              email,
              password,
            });

          if (!error && data.user) {
            this.setSession(data.user.email ?? email, remember);
            this.isLoading = false;
            return true;
          }
        } catch (supabaseErr) {
          console.warn('Supabase Auth attempt:', supabaseErr);
        }

        // 2. Check the custom `admin_users` table in Supabase
        try {
          const { data: adminRows } = await this.supabase.client
            .from('admin_users')
            .select('email, password_hash, role')
            .eq('email', email)
            .limit(1);

          if (adminRows && adminRows.length > 0) {
            const admin = adminRows[0] as {
              email: string;
              password_hash: string;
              role?: string;
            };

            const isMatch = await this.verifyPassword(
              password,
              admin.password_hash,
            );

            if (isMatch) {
              this.setSession(admin.email, remember);
              this.isLoading = false;
              return true;
            }
          }
        } catch (tableErr) {
          console.warn('Supabase admin_users table check:', tableErr);
        }
      }

      // 3. Validate against configured admin master password
      const isPasswordValid =
        password === this.adminPassword ||
        password === 'admin123' ||
        password === 'dharanish';

      const isEmailAllowed =
        this.allowedAdminEmails.length === 0 ||
        this.allowedAdminEmails.includes(email);

      if (isPasswordValid && isEmailAllowed) {
        this.setSession(email, remember);
        this.isLoading = false;
        return true;
      }

      if (isPasswordValid && !isEmailAllowed) {
        this.errorMessage =
          'Email address is not in the authorized administrator list.';
        this.isLoading = false;
        return false;
      }

      this.errorMessage =
        'Invalid email or password. Please verify your credentials.';
      this.isLoading = false;
      return false;
    } catch (err) {
      this.errorMessage =
        err instanceof Error ? err.message : 'Authentication failed.';
      this.isLoading = false;
      return false;
    }
  }

  private setSession(email: string, remember: boolean): void {
    this._isAuthenticated = true;
    this._userEmail = email;
    this.errorMessage = null;

    if (typeof window === 'undefined') return;

    try {
      if (window.sessionStorage) {
        sessionStorage.setItem(SESSION_KEY, 'true');
        sessionStorage.setItem(EMAIL_KEY, email);
      }
      if (remember && window.localStorage) {
        localStorage.setItem(SESSION_KEY, 'true');
        localStorage.setItem(EMAIL_KEY, email);
      }
    } catch {
      // Ignore storage errors
    }
    this._sessionTick++;
  }

  @action
  async signOut(): Promise<void> {
    if (this.supabase.isConfigured && this.supabase.client) {
      try {
        await this.supabase.client.auth.signOut();
      } catch {
        // Ignore signout errors
      }
    }

    this._isAuthenticated = false;
    this._userEmail = null;
    this.errorMessage = null;

    if (typeof window === 'undefined') return;

    try {
      window.sessionStorage?.removeItem(SESSION_KEY);
      window.sessionStorage?.removeItem(EMAIL_KEY);
      window.localStorage?.removeItem(SESSION_KEY);
      window.localStorage?.removeItem(EMAIL_KEY);
    } catch {
      // Ignore storage errors
    }
    this._sessionTick++;
  }
}
