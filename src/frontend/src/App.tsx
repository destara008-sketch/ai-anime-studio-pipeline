import { AuthenticatedApp } from "@/components/InternetIdentity";
import StudioPage from "@/pages/StudioPage";

export default function App() {
  return (
    <AuthenticatedApp
      title="Anime Story Studio"
      description="A private studio for the owner — architect a universe and write its episodes."
      className="flex min-h-dvh flex-col items-center justify-center gap-4 bg-background px-6 text-center text-foreground"
      buttonClassName="rounded-md bg-primary px-5 py-3 font-medium text-primary-foreground transition-smooth hover:bg-primary/90 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 disabled:opacity-60"
    >
      <StudioPage />
    </AuthenticatedApp>
  );
}
