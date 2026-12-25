"use client";

import { ChevronDownIcon } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { Link, usePathname } from "@/i18n/navigation";
import { routing } from "@/i18n/routing";

export default function LocaleSwitcher() {
  const locale = useLocale();
  const pathname = usePathname();
  const t = useTranslations("Header");
  const currentLabel =
    locale === "fa" ? t("switchToPersian") : t("switchToEnglish");

  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        render={
          <Button
            variant="ghost"
            size="sm"
            aria-label={t("language")}
            className="border-0 shadow-none"
          />
        }
      >
        {currentLabel}
        <ChevronDownIcon
          data-icon="inline-end"
          className="transition-transform duration-200 group-data-popup-open/button:rotate-180"
        />
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end">
        {routing.locales.map((nextLocale) => (
          <DropdownMenuItem
            key={nextLocale}
            render={<Link href={pathname} locale={nextLocale} />}
          >
            {nextLocale === "fa" ? t("switchToPersian") : t("switchToEnglish")}
          </DropdownMenuItem>
        ))}
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
