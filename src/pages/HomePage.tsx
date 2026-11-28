import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

export default function HomePage() {
  const { t } = useTranslation();

  return (
    <div className="home-page">
      <section className="hero-section">
        <div className="container hero-grid">
          <div className="hero-copy">
            <p className="eyebrow">{t("home.eyebrow")}</p>
            <h1>{t("home.title")}</h1>
            <p className="hero-description">{t("home.description")}</p>
            <div className="hero-actions">
              <Link className="button button-primary" to="/halls">
                {t("home.primaryAction")}
                <span aria-hidden="true">↗</span>
              </Link>
              <Link className="button button-secondary" to="/register">
                {t("home.secondaryAction")}
              </Link>
            </div>
          </div>

          <div className="hero-art" aria-hidden="true">
            <div className="art-halo" />
            <div className="art-ring art-ring-one" />
            <div className="art-ring art-ring-two" />
            <div className="art-flower">
              <span />
              <span />
              <span />
              <span />
              <span />
              <span />
            </div>
            <div className="art-spark art-spark-one">✦</div>
            <div className="art-spark art-spark-two">✧</div>
            <div className="art-caption">
              <span>{t("home.cardEyebrow")}</span>
              <strong>{t("home.cardTitle")}</strong>
            </div>
          </div>
        </div>
      </section>

      <section className="container home-details">
        <div className="home-section-heading">
          <p className="eyebrow">{t("home.sectionEyebrow")}</p>
          <h2>{t("home.sectionTitle")}</h2>
          <p>{t("home.sectionDescription")}</p>
        </div>
        <div className="search-preview">
          <div className="preview-heading">
            <span className="preview-icon" aria-hidden="true">
              ✧
            </span>
            <div>
              <p className="eyebrow">{t("home.cardEyebrow")}</p>
              <h3>{t("home.cardTitle")}</h3>
            </div>
          </div>
          <dl className="preview-details">
            <div>
              <dt>{t("home.regionLabel")}</dt>
              <dd>{t("home.regionValue")}</dd>
            </div>
            <div>
              <dt>{t("home.guestsLabel")}</dt>
              <dd>{t("home.guestsValue")}</dd>
            </div>
            <div>
              <dt>{t("home.dateLabel")}</dt>
              <dd>{t("home.dateValue")}</dd>
            </div>
          </dl>
          <p className="preview-note">{t("home.cardNote")}</p>
        </div>
      </section>
    </div>
  );
}
