import { Button } from "@/components/ui/button";

export function ErrorNotice({
  message,
  onRetry,
  ocid,
}: {
  message: string;
  onRetry: () => void;
  ocid: string;
}) {
  return (
    <div
      role="alert"
      data-ocid={ocid}
      className="flex flex-col gap-3 rounded-lg border border-destructive/40 bg-destructive/10 p-4 text-sm text-destructive sm:flex-row sm:items-center sm:justify-between"
    >
      <p className="min-w-0 break-words">{message}</p>
      <Button
        type="button"
        variant="outline"
        size="sm"
        data-ocid={`${ocid}.retry_button`}
        onClick={onRetry}
        className="shrink-0 border-destructive/40 text-destructive hover:bg-destructive/10 hover:text-destructive"
      >
        Retry
      </Button>
    </div>
  );
}
