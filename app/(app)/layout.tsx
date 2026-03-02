import { TabBar } from "@/components/app/tab-bar";

export default function AppLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="min-h-dvh bg-bg pb-[calc(56px+env(safe-area-inset-bottom))]">
      {children}
      <TabBar />
    </div>
  );
}
