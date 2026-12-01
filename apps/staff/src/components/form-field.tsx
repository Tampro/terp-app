import { TextField, type TextFieldProps } from '@terp/ui';
import { Controller, type Control, type FieldValues, type Path } from 'react-hook-form';

/** TextField bound to react-hook-form: value / onChange / onBlur + the field's error message under it. */
export function FormField<F extends FieldValues>({
  control,
  name,
  ...props
}: { control: Control<F>; name: Path<F> } & Omit<TextFieldProps, 'value' | 'onChangeText' | 'onBlur' | 'error'>) {
  return (
    <Controller
      control={control}
      name={name}
      render={({ field, fieldState }) => (
        <TextField
          {...props}
          value={(field.value as string | undefined) ?? ''}
          onChangeText={field.onChange}
          onBlur={field.onBlur}
          error={fieldState.error?.message}
        />
      )}
    />
  );
}
