"use client";

import { motion } from "framer-motion";
import Image from "next/image";

const features = [
  {
    title: "Commit & Stake",
    description: "Stake your Stacks (STX) or sBTC into a secure SIP-010 vault. Commit to a daily workout streak. Miss a day? Your stake gets slashed.",
    image: "/images/watch-1.png",
    alignment: "left",
  },
  {
    title: "Log Daily Activity",
    description: "Use the FitSats Watch App to track your workouts. Tap to log, securely signed and verified directly your device.",
    image: "/images/watch-2.png",
    alignment: "right",
  },
  {
    title: "Claim Real Rewards",
    description: "Succeed in your challenge and claim your share of the staked pool. Auto-claim right from your wrist to your Stacks wallet.",
    image: "/images/watch-3.png",
    alignment: "left",
  }
];

export default function FeatureShowcase() {
  return (
    <section className="py-24 bg-background relative z-10">
      <div className="container mx-auto px-6 lg:px-12">
        <div className="text-center mb-20 max-w-3xl mx-auto">
          <h2 className="text-4xl md:text-5xl font-bold tracking-tight text-white mb-6">
            Fitness powered by <span className="text-fit-green">Web3</span>.
          </h2>
          <p className="text-lg text-white/60">
            No empty steps. Every workout builds your health and your Bitcoin stack. FitSats connects your smartwatch activity to the Stacks blockchain.
          </p>
        </div>

        <div className="space-y-32">
          {features.map((feature, idx) => (
            <div 
              key={idx} 
              className={`flex flex-col md:flex-row items-center justify-between gap-12 ${
                feature.alignment === 'right' ? 'md:flex-row-reverse' : ''
              }`}
            >
              <motion.div 
                initial={{ opacity: 0, x: feature.alignment === 'left' ? -50 : 50 }}
                whileInView={{ opacity: 1, x: 0 }}
                viewport={{ once: true, margin: "-100px" }}
                transition={{ duration: 0.7 }}
                className="w-full md:w-1/2"
              >
                <div className="relative group perspective-1000">
                  <div className="absolute inset-0 bg-gradient-to-tr from-fit-orange/20 to-fit-green/20 rounded-[3rem] blur-2xl group-hover:blur-3xl transition-all duration-500 opacity-50" />
                  <div className="relative aspect-[4/5] max-w-[320px] mx-auto transition-transform duration-700 hover:rotate-y-6 hover:-rotate-x-6 hover:scale-105">
                    <img
                      src={feature.image}
                      alt={feature.title}
                      className="object-contain w-full h-full drop-shadow-[0_0_40px_rgba(34,197,94,0.15)]"
                    />
                  </div>
                </div>
              </motion.div>
              
              <motion.div 
                initial={{ opacity: 0, y: 30 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true, margin: "-100px" }}
                transition={{ duration: 0.7, delay: 0.2 }}
                className="w-full md:w-1/2 space-y-6"
              >
                <div className="h-12 w-12 rounded-2xl bg-white/5 border border-white/10 flex items-center justify-center text-fit-orange font-bold text-xl mb-4">
                  0{idx + 1}
                </div>
                <h3 className="text-3xl md:text-4xl font-bold text-white tracking-tight">
                  {feature.title}
                </h3>
                <p className="text-xl text-white/60 leading-relaxed font-light">
                  {feature.description}
                </p>
              </motion.div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
