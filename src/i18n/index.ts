import { en, type FinWiseTranslationDictionary } from './en';
import { ms } from './ms';
import { zh } from './zh';

export type SupportedLocale = 'en' | 'ms' | 'zh';

export const TRANSLATIONS: Record<SupportedLocale, FinWiseTranslationDictionary> = {
  en,
  ms,
  zh
};

export function getDictionary(locale: SupportedLocale = 'en'): FinWiseTranslationDictionary {
  return TRANSLATIONS[locale] ?? en;
}

export { en, ms, zh };
export type { FinWiseTranslationDictionary };
