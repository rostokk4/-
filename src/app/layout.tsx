import './globals.css';
import type { Metadata } from 'next';
import { ReactNode } from 'react';
export const metadata: Metadata = { title: 'Замена на ПВЗ', description: 'Платформа поиска замен на смены в ПВЗ' };
export default function RootLayout({ children }: { children: ReactNode }) { return <html lang="ru"><body>{children}</body></html>; }
