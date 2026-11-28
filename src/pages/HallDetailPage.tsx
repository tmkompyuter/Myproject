import { useParams } from "react-router-dom";
import PlaceholderPage from "./PlaceholderPage";

export default function HallDetailPage() {
  const { id } = useParams<{ id: string }>();

  return <PlaceholderPage pageKey="hallDetail" hallIdentifier={id} />;
}
