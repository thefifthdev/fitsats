import './globals.css';

export const metadata = {
  title: 'FitSats - The Fitness App on Stacks',
  description: 'Download FitSats for your iOS and Android smartwatches. Earn sBTC by keeping your fitness streak alive.',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="antialiased selection:bg-fit-orange selection:text-white font-sans">
        {children}
      </body>
    </html>
  );
}
