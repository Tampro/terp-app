import { zodResolver } from '@hookform/resolvers/zod';
import { useT } from '@terp/i18n';
import { AppText, Button, ErrorView, Loading, Screen, useTheme } from '@terp/ui';
import { router, Stack } from 'expo-router';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';

import { FormField } from '@/components/form-field';
import { ApiError } from '@/lib/api';
import { getProfileSchema, type TProfileSchema } from '@/lib/schemas';
import { session } from '@/lib/session';
import { useLoad } from '@/lib/use-load';
import { MeApi } from '@/services/staff.service';

/**
 * Edit my profile (S-02). PUT /me/profile is a full replacement: the current avatarFileId is sent back unchanged
 * (changing the avatar needs MEDIA_UPLOAD for employees: G-18). Username is shown, never editable.
 */
export default function EditProfile() {
  const t = useT();
  const theme = useTheme();
  const profile = useLoad(() => MeApi.profile());
  const [error, setError] = useState('');
  const form = useForm<TProfileSchema>({
    resolver: zodResolver(getProfileSchema(t)),
    mode: 'onTouched',
    defaultValues: { fullName: '', email: '', mobile: '' },
  });

  useEffect(() => {
    if (profile.data)
      form.reset({ fullName: profile.data.fullName ?? '', email: profile.data.email ?? '', mobile: profile.data.mobile ?? '' });
  }, [profile.data, form]);

  if (profile.loading) return <Loading />;
  if (profile.error || !profile.data)
    return <ErrorView message={profile.error?.message ?? '-'} onRetry={profile.reload} retryLabel={t('state.retry')} />;

  const p = profile.data;
  const submit = form.handleSubmit(async (v) => {
    setError('');
    try {
      await MeApi.saveProfile({
        fullName: v.fullName.trim(),
        email: v.email.trim(),
        mobile: v.mobile.trim() || null,
        avatarFileId: p.avatarFileId ?? null,
      });
      await session.refreshMe();
      router.back();
    } catch (e) {
      setError(e instanceof ApiError ? e.message : String(e));
    }
  });

  return (
    <Screen scroll testID="profile-edit">
      <Stack.Screen options={{ title: t('me.edit') }} />
      <AppText variant="label">{t('profile.username')}</AppText>
      <AppText testID="profile-username">{p.username ?? '-'}</AppText>
      <FormField control={form.control} name="fullName" testID="profile-fullName" label={t('profile.fullName')} autoComplete="name" />
      <FormField
        control={form.control}
        name="email"
        testID="profile-email"
        label={t('common.email')}
        keyboardType="email-address"
        autoCapitalize="none"
        autoComplete="email"
      />
      {!p.superAdmin && (
        <FormField
          control={form.control}
          name="mobile"
          testID="profile-mobile"
          label={t('profile.mobile')}
          keyboardType="phone-pad"
          autoComplete="tel"
        />
      )}
      {!!error && (
        <AppText testID="profile-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="profile-save" title={t('common.save')} onPress={submit} />
    </Screen>
  );
}
