import { Route, Routes } from "react-router-dom";
import SiteLayout from "./components/SiteLayout";
import HallDetailPage from "./pages/HallDetailPage";
import HomePage from "./pages/HomePage";
import PlaceholderPage from "./pages/PlaceholderPage";

export default function App() {
  return (
    <Routes>
      <Route element={<SiteLayout />}>
        <Route index element={<HomePage />} />
        <Route
          path="halls"
          element={<PlaceholderPage pageKey="halls" action={{ to: "/", label: "home" }} />}
        />
        <Route path="halls/:id" element={<HallDetailPage />} />
        <Route
          path="login"
          element={<PlaceholderPage pageKey="login" action={{ to: "/register", label: "register" }} />}
        />
        <Route
          path="register"
          element={<PlaceholderPage pageKey="register" action={{ to: "/login", label: "login" }} />}
        />
        <Route path="requests" element={<PlaceholderPage pageKey="requests" />} />
        <Route path="manage" element={<PlaceholderPage pageKey="manage" />} />
        <Route path="admin" element={<PlaceholderPage pageKey="admin" />} />
        <Route
          path="*"
          element={<PlaceholderPage pageKey="notFound" action={{ to: "/", label: "home" }} />}
        />
      </Route>
    </Routes>
  );
}
