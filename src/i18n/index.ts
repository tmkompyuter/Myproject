import i18n from "i18next";
import { initReactI18next } from "react-i18next";
import en from "./locales/en.json";
import ru from "./locales/ru.json";
import tk from "./locales/tk.json";

export const LANGUAGE_STORAGE_KEY = "toy-mekany-language";
export const SUPPORTED_LANGUAGES = ["tk", "en", "ru"] as const;
export type AppLanguage = (typeof SUPPORTED_LANGUAGES)[number];

function getInitialLanguage(): AppLanguage {
  if (typeof window === "undefined") return "tk";

  try {
    const savedLanguage = window.localStorage.getItem(LANGUAGE_STORAGE_KEY);
    if (SUPPORTED_LANGUAGES.includes(savedLanguage as AppLanguage)) {
      return savedLanguage as AppLanguage;
    }
  } catch {
    // The default language still works when browser storage is unavailable.
  }

  return "tk";
}

export const i18nReady = i18n.use(initReactI18next).init({
  resources: {
    tk: { translation: tk },
    en: { translation: en },
    ru: { translation: ru },
  },
  lng: getInitialLanguage(),
  fallbackLng: "tk",
  supportedLngs: [...SUPPORTED_LANGUAGES],
  interpolation: { escapeValue: false },
  react: { useSuspense: false },
});

export default i18n;
