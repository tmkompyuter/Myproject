import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";
import PageIntro from "../components/PageIntro";

export type PlaceholderPageKey =
  | "halls"
  | "hallDetail"
  | "login"
  | "register"
  | "requests"
  | "manage"
  | "admin"
  | "notFound";

type ActionLabel = "home" | "login" | "register";

type PlaceholderPageProps = {
  pageKey: PlaceholderPageKey;
  hallIdentifier?: string;
  action?: {
    to: string;
    label: ActionLabel;
  };
};

export default function PlaceholderPage({
  pageKey,
  hallIdentifier,
  action,
}: PlaceholderPageProps) {
  const { t } = useTranslation();
  const page = `pages.${pageKey}`;

  return (
    <div className="page-shell">
      <PageIntro
        eyebrow={t(`${page}.eyebrow`)}
        title={t(`${page}.title`)}
        description={t(`${page}.description`)}
      />
      <section className="container placeholder-section">
        <div className="placeholder-card">
          <span className="placeholder-mark" aria-hidden="true">
            ✧
          </span>
          <p className="eyebrow">{t("common.comingSoon")}</p>
          <p className="placeholder-note">{t(`${page}.note`)}</p>
          {pageKey === "hallDetail" && hallIdentifier ? (
            <p className="hall-identifier">{t(`${page}.identifier`, { id: hallIdentifier })}</p>
          ) : null}
          {action ? (
            <Link className="button button-primary" to={action.to}>
              {t(`common.${action.label}`)}
            </Link>
          ) : null}
        </div>
      </section>
    </div>
  );
}
