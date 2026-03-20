"use client";

import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";

export default function Home() {
  const [showToast, setShowToast] = useState(false);

  const handleDownloadClick = () => {
    setShowToast(true);
    setTimeout(() => setShowToast(false), 3000);
  };

  return (
    <main className="h-screen w-full bg-[#0a0a0a] text-white overflow-hidden relative font-sans flex flex-col justify-between">
      {/* Subtle background glow */}
      <div className="absolute top-[40%] right-[10%] w-[900px] h-[900px] bg-white/[0.03] rounded-full blur-[120px] pointer-events-none" />
      <div className="absolute bottom-[-20%] left-[-10%] w-[600px] h-[600px] bg-fit-orange/[0.02] rounded-full blur-[150px] pointer-events-none" />

      {/* Top Navigation */}
      <nav className="flex items-center justify-between px-16 py-10 relative z-10 w-full">
        {/* Logo matching the dot style of Fitbit */}
        <div className="flex items-center gap-2 cursor-pointer">
           <div className="flex gap-[3px]">
             <div className="w-[5px] h-[5px] rounded-full bg-white/40" />
             <div className="w-[5px] h-[5px] rounded-full bg-white/70" />
             <div className="w-[5px] h-[5px] rounded-full bg-fit-orange/80" />
           </div>
           <span className="text-xl font-[300] tracking-wide ml-1">FitSats</span>
        </div>
        
        {/* Links strictly matching the thin, small uppercase style */}
        <div className="hidden md:flex items-center gap-12 text-[10px] font-[400] uppercase tracking-[0.25em] text-white/50">
          <a href="#" className="hover:text-white transition-colors">Store</a>
          <a href="#" className="hover:text-white transition-colors">Products</a>
          <a href="#" className="hover:text-white transition-colors">Accessories</a>
          <a href="#" className="hover:text-white transition-colors">Services</a>
          <a href="#" className="hover:text-white transition-colors">Apparel</a>
          {/* Magnifying glass circle proxy */}
          <div className="w-3.5 h-3.5 rounded-full border border-white/40 ml-4 relative after:content-[''] after:w-1.5 after:h-[1px] after:bg-white/40 after:absolute after:-bottom-0.5 after:-right-1 after:rotate-45 hover:border-white after:hover:bg-white transition-all cursor-pointer" />
        </div>
      </nav>

      {/* Main Content Area */}
      <div className="flex-1 flex items-center relative z-10 w-full">
        {/* Social Icons - Far Left Vertical */}
        <div className="absolute left-8 top-1/2 -translate-y-1/2 flex flex-col gap-8 text-[10px] font-bold text-white/20 uppercase">
          <a href="#" className="hover:text-white/60 transition-colors">F</a>
          <a href="#" className="hover:text-white/60 transition-colors">T</a>
          <a href="#" className="hover:text-white/60 transition-colors">i</a>
          <a href="#" className="hover:text-white/60 transition-colors">G</a>
        </div>

        {/* Hero Text */}
        <div className="w-1/2 pl-32 pr-8 mt-[-10vh]">
          <motion.div
            initial={{ opacity: 0, x: -30 }}
            animate={{ opacity: 1, x: 0 }}
            transition={{ duration: 1, ease: "easeOut" }}
          >
            <p className="text-[13px] font-[400] text-white/40 mb-6 tracking-wide">
              Introducing the new
            </p>
            <h1 className="flex flex-col mb-8">
              <span className="text-[5.5rem] leading-[1.05] font-[200] tracking-[-0.03em] text-white/95">
                FitSats App
              </span>
              <span className="text-[5rem] leading-[1] font-[200] tracking-[-0.02em] text-[#333333]">
                Watch
              </span>
            </h1>
            <p className="text-white/50 text-[13px] max-w-sm leading-relaxed mb-10 font-light tracking-wide">
              FitSats connects your smartwatch activity to the Stacks blockchain. Turn your daily health routine into real Bitcoin rewards by staking on your success.
            </p>
            <div className="flex gap-5">
              <button 
                onClick={handleDownloadClick}
                className="flex items-center gap-3 px-6 py-2.5 rounded-full bg-white/[0.03] hover:bg-white-[0.08] border border-white/10 transition-colors text-xs tracking-wider uppercase text-white/70 hover:text-white"
              >
                <svg viewBox="0 0 24 24" fill="currentColor" className="w-4 h-4"><path d="M17.05 20.28c-.98.95-2.05.8-3.08.35-1.09-.46-2.09-.48-3.24 0-1.44.62-2.2.44-3.06-.35C2.79 15.25 3.51 7.59 9.05 7.31c1.35.07 2.29.74 3.08.8 1.18-.04 2.26-.79 3.59-.76 1.56.12 2.95.82 3.83 2.14-3.12 1.94-2.61 6.23.49 7.42-.71 1.76-1.57 3.33-2.99 3.37zM12.03 7.25c-.15-2.23 1.66-4.07 3.74-4.25.29 2.58-2.34 4.5-3.74 4.25z"/></svg>
                iOS App
              </button>
              <button 
                onClick={handleDownloadClick}
                className="flex items-center gap-3 px-6 py-2.5 rounded-full bg-white/[0.03] hover:bg-white-[0.08] border border-white/10 transition-colors text-xs tracking-wider uppercase text-white/70 hover:text-white"
              >
                <svg viewBox="0 0 24 24" fill="currentColor" className="w-4 h-4"><path d="M17.523 15.3414C17.523 15.3414 16.208 18.2344 14.464 19.3824C12.72 20.5304 11.233 20.5974 11.233 20.5974C11.233 20.5974 9.697 20.5304 7.953 19.3824C6.209 18.2344 4.894 15.3414 4.894 15.3414L3.196 15.8204L2.857 14.6524C2.857 14.6524 3.791 12.0014 4.215 10.9574C4.639 9.9134 5.38 8.4484 5.38 8.4484L6.471 9.0714C6.471 9.0714 7.55 7.1574 8.217 6.0084C8.884 4.8594 9.17 4.1034 9.17 4.1034L8.356 3.4244L9.071 2.5644C9.071 2.5644 10.16 3.2054 11.233 3.4244C12.306 3.6434 13.35 3.4244 13.35 3.4244L14.075 2.5644L14.781 3.4244L13.977 4.1034C13.977 4.1034 14.263 4.8594 14.93 6.0084C15.597 7.1574 16.676 9.0714 16.676 9.0714L17.767 8.4484C17.767 8.4484 18.508 9.9134 18.932 10.9574C19.356 12.0014 20.29 14.6524 20.29 14.6524L19.951 15.8204L17.523 15.3414Z"/></svg>
                Android
              </button>
            </div>
          </motion.div>
        </div>

        {/* Product Image */}
        <div className="absolute right-[5%] top-[50%] -translate-y-1/2 w-[45%] h-[100%] flex items-center justify-center pointer-events-none">
          <motion.img 
            initial={{ opacity: 0, scale: 0.95, x: 50 }}
            animate={{ opacity: 1, scale: 1, x: 0 }}
            transition={{ duration: 1.2, ease: "easeOut", delay: 0.2 }}
            src="/images/watch-1.png" 
            alt="FitSats App running on Smartwatch"
            className="object-contain h-[65%] max-h-[800px] w-auto drop-shadow-2xl" 
          />
        </div>
      </div>

      {/* Bottom Features Horizontal Bar */}
      <motion.div 
        initial={{ opacity: 0, y: 30 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 1, delay: 0.5 }}
        className="w-full flex items-start gap-12 px-32 pb-16 relative z-10"
      >
        {/* Feature 1 */}
        <div className="max-w-[220px] flex-1">
          <div className="w-4 h-4 text-white mb-4">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5"><path d="M12 20V10m0 0l-3 3m3-3l3 3m-9 4h12" strokeLinecap="round" strokeLinejoin="round"/></svg>
          </div>
          <h3 className="text-[11px] font-[600] uppercase tracking-wider text-white mb-2">Stake to Commit</h3>
          <p className="text-[11px] text-[#666666] leading-relaxed font-[400]">
             Get personalized routines that play on your wrist. Lock STX or sBTC to guarantee your daily workout.
          </p>
        </div>

        {/* Feature 2 */}
        <div className="max-w-[220px] flex-1">
          <div className="w-4 h-4 text-white mb-4">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5"><path d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" strokeLinecap="round" strokeLinejoin="round"/></svg>
          </div>
          <h3 className="text-[11px] font-[600] uppercase tracking-wider text-white mb-2">Track Activity</h3>
          <p className="text-[11px] text-[#666666] leading-relaxed font-[400]">
            With a multi-day battery life of 4+ days, FitSats directly logs your morning, night, and everything in between.
          </p>
        </div>

        {/* Feature 3 */}
        <div className="max-w-[220px] flex-1">
          <div className="w-4 h-4 text-white mb-4">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5"><path d="M13 10V3L4 14h7v7l9-11h-7z" strokeLinecap="round" strokeLinejoin="round"/></svg>
          </div>
          <h3 className="text-[11px] font-[600] uppercase tracking-wider text-white mb-2">Secure Proof</h3>
          <p className="text-[11px] text-[#666666] leading-relaxed font-[400]">
            Every workout leverages completely localized, cryptographically signed activity proofs preventing fake steps.
          </p>
        </div>

        {/* Feature 4 */}
        <div className="max-w-[220px] flex-1">
          <div className="w-4 h-4 text-white mb-4">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5"><path d="M12 6V4m0 2a2 2 0 100 4m0-4a2 2 0 110 4m-6 8a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4m6 6v10m6-2a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4" strokeLinecap="round" strokeLinejoin="round"/></svg>
          </div>
          <h3 className="text-[11px] font-[600] uppercase tracking-wider text-white mb-2">Earn Real Yield</h3>
          <p className="text-[11px] text-[#666666] leading-relaxed font-[400]">
            Claim rewards directly to your Stacks wallet from the pooled slashes of missed routines every epoch.
          </p>
        </div>

        {/* Progress indicator matching bottom far left */}
        <div className="absolute left-8 bottom-16 flex gap-2">
           <div className="w-[5px] h-[5px] rounded-full bg-white/30" />
           <div className="w-[5px] h-[5px] rounded-full bg-white" />
           <div className="w-[5px] h-[5px] rounded-full bg-white/30" />
           <div className="w-[5px] h-[5px] rounded-full bg-white/30" />
        </div>
      </motion.div>

      {/* Stylish Toast Notification */}
      <AnimatePresence>
        {showToast && (
          <motion.div 
            initial={{ opacity: 0, y: 50, scale: 0.95 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            transition={{ duration: 0.3 }}
            className="fixed bottom-10 left-1/2 -translate-x-1/2 z-50 bg-[#161616]/80 backdrop-blur-xl border border-white/10 px-8 py-4 rounded-full flex items-center gap-4 shadow-[0_10px_40px_rgba(0,0,0,0.5)]"
          >
            <div className="w-2.5 h-2.5 rounded-full bg-fit-orange animate-pulse shadow-[0_0_10px_rgba(255,91,34,0.6)]" />
            <span className="text-sm font-[400] tracking-wide text-white/90">
              App coming soon to the stores.
            </span>
          </motion.div>
        )}
      </AnimatePresence>
    </main>
  );
}
