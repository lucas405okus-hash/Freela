import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Freela Já | Seu serviço, seu horário",
  description: "Encontre profissionais ou conquiste novas oportunidades perto de você."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="pt-BR"><body>{children}</body></html>;
}
