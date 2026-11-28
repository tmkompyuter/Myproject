import { useEffect } from "react";
import { Link, NavLink, Outlet } from "react-router-dom";
import { useTranslation } from "react-i18next";
import LanguageSwitcher from "./LanguageSwitcher";

export default function SiteLayout() {
  const { i18n, t } = useTranslation();

  useEffect(() => {
    const language = (i18n.resolvedLanguage ?? i18n.language).split("-")[0];
    document.documentElement.lang = language;
    document.title = `${t("app.name")} — ${t("app.tagline")}`;
    document
      .querySelector('meta[name="description"]')
      ?.setAttribute("content", t("app.description"));
  }, [i18n.language, i18n.resolvedLanguage, t]);

  return (
    <div className="site-shell">
      <header className="site-header">
        <div className="container header-container">
          <div className="header-topline">
            <Link className="brand" to="/" aria-label={t("app.homeLabel")}>
              <span className="brand-mark" aria-hidden="true">
                ✦
              </span>
              <span className="brand-name">{t("app.name")}</span>
            </Link>
            <div className="header-tools">
              <LanguageSwitcher />
              <Link className="login-link" to="/login">
                {t("nav.login")}
              </Link>
            </div>
          </div>

          <nav className="primary-nav" aria-label={t("nav.main")}>
            <NavLink className={({ isActive }) => `nav-link${isActive ? " is-active" : ""}`} end to="/">
              {t("nav.home")}
            </NavLink>
            <NavLink className={({ isActive }) => `nav-link${isActive ? " is-active" : ""}`} to="/halls">
              {t("nav.halls")}
            </NavLink>
            <NavLink className={({ isActive }) => `nav-link${isActive ? " is-active" : ""}`} to="/requests">
              {t("nav.requests")}
            </NavLink>
            <NavLink className={({ isActive }) => `nav-link${isActive ? " is-active" : ""}`} to="/manage">
              {t("nav.manage")}
            </NavLink>
            <NavLink className={({ isActive }) => `nav-link${isActive ? " is-active" : ""}`} to="/admin">
              {t("nav.admin")}
            </NavLink>
          </nav>
        </div>
      </header>

      <main className="site-main" id="main-content">
        <Outlet />
      </main>

      <footer className="site-footer">
        <div className="container footer-grid">
          <div className="footer-brand">
            <Link className="brand footer-brand-link" to="/" aria-label={t("app.homeLabel")}>
              <span className="brand-mark" aria-hidden="true">
                ✦
              </span>
              <span className="brand-name">{t("app.name")}</span>
            </Link>
            <p>{t("footer.description")}</p>
          </div>
          <div className="footer-column">
            <h2>{t("footer.explore")}</h2>
            <Link to="/">{t("nav.home")}</Link>
            <Link to="/halls">{t("nav.halls")}</Link>
          </div>
          <div className="footer-column">
            <h2>{t("footer.account")}</h2>
            <Link to="/login">{t("nav.login")}</Link>
            <Link to="/register">{t("nav.register")}</Link>
            <Link to="/requests">{t("nav.requests")}</Link>
          </div>
        </div>
        <div className="container footer-bottom">
          <p>{t("footer.copyright", { year: new Date().getFullYear() })}</p>
        </div>
      </footer>
    </div>
  );
}
