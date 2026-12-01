import type { TranslationKey } from '@terp/i18n';
import { z } from 'zod';

type T = (key: TranslationKey, params?: Record<string, string | number>) => string;

/** Limits copied from the backend forms (iam AuthForms / ProfileService), checked 2026-12-01. */

export const getLoginSchema = (t: T) =>
  z.object({
    username: z.string().trim().min(1, t('common.required')).max(100, t('common.maxLength', { n: 100 })),
    password: z.string().min(1, t('common.required')).max(128, t('common.maxLength', { n: 128 })),
  });
export type TLoginSchema = z.infer<ReturnType<typeof getLoginSchema>>;

export const getForgotSchema = (t: T) =>
  z.object({
    email: z.string().trim().min(1, t('common.required')).max(255, t('common.maxLength', { n: 255 })).email(t('common.invalidEmail')),
  });
export type TForgotSchema = z.infer<ReturnType<typeof getForgotSchema>>;

/** New password: 8..128 (+ the realm policy, checked by the backend: AUTH_007), typed twice. */
const newPassword = (t: T) =>
  z.string().min(8, t('common.minLength', { n: 8 })).max(128, t('common.maxLength', { n: 128 }));

export const getInitialPasswordSchema = (t: T) =>
  z
    .object({ newPassword: newPassword(t), confirmPassword: z.string().min(1, t('common.required')) })
    .refine((v) => v.newPassword === v.confirmPassword, { path: ['confirmPassword'], message: t('common.passwordsDiffer') });
export type TInitialPasswordSchema = z.infer<ReturnType<typeof getInitialPasswordSchema>>;

export const getChangePasswordSchema = (t: T) =>
  z
    .object({
      currentPassword: z.string().min(1, t('common.required')).max(128, t('common.maxLength', { n: 128 })),
      newPassword: newPassword(t),
      confirmPassword: z.string().min(1, t('common.required')).max(128, t('common.maxLength', { n: 128 })),
    })
    .refine((v) => v.newPassword === v.confirmPassword, { path: ['confirmPassword'], message: t('common.passwordsDiffer') });
export type TChangePasswordSchema = z.infer<ReturnType<typeof getChangePasswordSchema>>;

/** ProfileForm: mobile @Pattern `^$|[0-9+()\-. ]{3,30}`. */
export const getProfileSchema = (t: T) =>
  z.object({
    fullName: z.string().trim().min(1, t('common.required')).max(255, t('common.maxLength', { n: 255 })),
    email: z.string().trim().min(1, t('common.required')).max(255, t('common.maxLength', { n: 255 })).email(t('common.invalidEmail')),
    mobile: z
      .string()
      .trim()
      .regex(/^$|^[0-9+()\-. ]{3,30}$/, t('profile.invalidMobile')),
  });
export type TProfileSchema = z.infer<ReturnType<typeof getProfileSchema>>;
