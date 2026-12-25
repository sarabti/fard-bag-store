import Image from "next/image";
import { getTranslations } from "next-intl/server";
import LocaleSwitcher from "@/components/locale-switcher";
import { Link } from "@/i18n/navigation";

export default async function Header() {
  const t = await getTranslations("Header");

  return (
    <header className="w-full border-b bg-background">
      <div className="mx-auto flex w-full max-w-6xl items-center justify-between gap-3 px-4 py-3 sm:px-6">
        <Link
          href="/"
          aria-label={t("home")}
          className="flex min-w-0 items-center gap-2 sm:gap-3"
        >
          <Image
            src="/images/logo.svg"
            alt={t("logoAlt")}
            width={48}
            height={56}
            priority
            unoptimized
            className="h-10 w-auto shrink-0 sm:h-12"
          />
          <span className="truncate text-base font-bold sm:text-xl md:text-2xl">
            {t("title")}
          </span>
        </Link>
        <LocaleSwitcher />
      </div>
    </header>
  );
}
