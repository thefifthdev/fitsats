"use client";

import { motion } from "framer-motion";
import { Download, Apple, Watch } from "lucide-react";

export default function Hero() {
  return (
    <section className="relative w-full min-h-screen flex items-center justify-center pt-20 pb-16 overflow-hidden">
      {/* Background gradients */}
      <div className="absolute top-0 left-0 w-full h-full overflow-hidden -z-10">
        <div className="absolute top-[-10%] left-[-10%] w-[40%] h-[40%] bg-fit-orange/20 rounded-full blur-[120px]" />
        <div className="absolute bottom-[20%] right-[-10%] w-[40%] h-[40%] bg-fit-green/10 rounded-full blur-[120px]" />
      </div>

      <div className="container mx-auto px-6 lg:px-12 relative z-10 text-center flex flex-col items-center">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, ease: "easeOut" }}
          className="max-w-4xl flex flex-col items-center"
        >
          <div className="inline-flex items-center space-x-2 px-4 py-2 rounded-full bg-white/5 border border-white/10 mb-8 backdrop-blur-md">
            <span className="w-2 h-2 rounded-full bg-fit-green animate-pulse" />
            <span className="text-sm font-medium text-white/80 tracking-wide uppercase">Live on Stacks</span>
          </div>
          
          <h1 className="text-5xl md:text-7xl font-bold tracking-tight text-white mb-6 leading-tight">
            Your Fitness, <br />
            <span className="gradient-text">Your Sats.</span>
          </h1>
          
          <p className="text-lg md:text-xl text-white/60 mb-10 max-w-2xl font-light">
            Turn your daily workouts into Bitcoin rewards on Stacks. Keep your streak alive, stake your sats, and earn directly from your smartwatch.
          </p>

          <div className="flex flex-col sm:flex-row items-center justify-center gap-4">
            <button className="flex items-center space-x-2 bg-fit-orange hover:bg-fit-orange/90 text-white px-8 py-4 rounded-full font-semibold transition-all hover:scale-105 active:scale-95 shadow-[0_0_20px_rgba(255,91,34,0.3)]">
              <Apple className="w-5 h-5" />
              <span>Download for watchOS</span>
            </button>
            <button className="flex items-center space-x-2 bg-white/10 hover:bg-white/15 text-white px-8 py-4 rounded-full font-semibold transition-all hover:scale-105 active:scale-95 backdrop-blur-md border border-white/5">
              <Watch className="w-5 h-5" />
              <span>Download for WearOS</span>
            </button>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
