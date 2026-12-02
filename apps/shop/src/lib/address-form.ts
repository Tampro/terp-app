import type { Address, AddressInput } from '@/services/shop.service';

/** MEM_008 beyond this. */
export const MAX_ADDRESSES = 10;

/** Editable form values (strings while typing). */
export interface AddressDraft {
  label: string;
  recipientName: string;
  phone: string;
  postcode: string;
  address1: string;
  address2: string;
  deliveryNote: string;
  lat?: number;
  lon?: number;
  isDefault: boolean;
}

export type AddressField = 'label' | 'recipientName' | 'phone' | 'postcode' | 'address1' | 'address2' | 'deliveryNote' | 'position';

export const EMPTY_ADDRESS: AddressDraft = {
  label: '',
  recipientName: '',
  phone: '',
  postcode: '',
  address1: '',
  address2: '',
  deliveryNote: '',
  isDefault: false,
};

export function draftOf(a: Address): AddressDraft {
  const num = (v: unknown) => (v == null || v === '' || Number.isNaN(Number(v)) ? undefined : Number(v));
  return {
    label: a.label ?? '',
    recipientName: a.recipientName ?? '',
    phone: a.phone ?? '',
    postcode: a.postcode ?? '',
    address1: a.address1 ?? '',
    address2: a.address2 ?? '',
    deliveryNote: a.deliveryNote ?? '',
    lat: num(a.lat),
    lon: num(a.lon),
    isDefault: !!a.isDefault,
  };
}

/**
 * The backend form's limits (member-service AddressForm): label ≤ 30, recipient ≤ 50, phone 9–11 digits ('-' and spaces
 * ignored), postcode 5 digits, address1 ≤ 200, address2 / note ≤ 200, position required. Returns the first problem per
 * field as an i18n key.
 */
export function addressProblems(d: AddressDraft): Partial<Record<AddressField, 'common.required' | 'addr.badPhone' | 'addr.badPostcode' | 'addr.tooLong' | 'addr.noPosition'>> {
  const p: ReturnType<typeof addressProblems> = {};
  const need = (k: AddressField, v: string, max: number) => {
    if (!v.trim()) p[k] = 'common.required';
    else if (v.trim().length > max) p[k] = 'addr.tooLong';
  };
  need('label', d.label, 30);
  need('recipientName', d.recipientName, 50);
  need('address1', d.address1, 200);
  const digits = d.phone.replace(/[\s-]/g, '');
  if (!digits) p.phone = 'common.required';
  else if (!/^\d{9,11}$/.test(digits)) p.phone = 'addr.badPhone';
  if (!d.postcode.trim()) p.postcode = 'common.required';
  else if (!/^\d{5}$/.test(d.postcode.trim())) p.postcode = 'addr.badPostcode';
  if (d.address2.trim().length > 200) p.address2 = 'addr.tooLong';
  if (d.deliveryNote.trim().length > 200) p.deliveryNote = 'addr.tooLong';
  if (d.lat == null || d.lon == null) p.position = 'addr.noPosition';
  return p;
}

export function toInput(d: AddressDraft): AddressInput {
  return {
    label: d.label.trim(),
    recipientName: d.recipientName.trim(),
    phone: d.phone.trim(),
    postcode: d.postcode.trim(),
    address1: d.address1.trim(),
    address2: d.address2.trim() || undefined,
    deliveryNote: d.deliveryNote.trim() || undefined,
    lat: d.lat as number,
    lon: d.lon as number,
    isDefault: d.isDefault,
  };
}
