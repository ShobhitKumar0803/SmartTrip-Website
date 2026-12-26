import { DestinationDetailClient } from "@/components/DestinationDetailClient";
import { ALL_DESTINATIONS } from "@/lib/catalog";

export function generateStaticParams() {
  return ALL_DESTINATIONS.map((dest) => ({ id: dest.id }));
}

export default async function DestinationDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  return <DestinationDetailClient destinationId={id} />;
}
