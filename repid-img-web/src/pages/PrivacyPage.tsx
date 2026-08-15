import React from 'react';
import { ShieldCheck, Mail, ArrowLeft, Lock } from 'lucide-react';
import { Link } from 'react-router-dom';

export const PrivacyPage: React.FC = () => {
  return (
    <div className="bg-slate-950 text-slate-300 font-inter min-h-screen py-12 lg:py-20">
      <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
        
        {/* Back Link */}
        <Link
          to="/"
          className="inline-flex items-center gap-2 text-sm font-semibold text-blue-400 hover:text-blue-300 transition-colors mb-8"
        >
          <ArrowLeft className="w-4 h-4" />
          Back to Home
        </Link>

        {/* Page Header */}
        <div className="space-y-4 mb-12 pb-8 border-b border-slate-800">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-blue-500/10 text-blue-400 border border-blue-500/20 text-xs font-semibold uppercase tracking-wider">
            <Lock className="w-3.5 h-3.5" />
            Official Privacy Document
          </div>
          <h1 className="font-outfit text-3xl sm:text-5xl font-extrabold text-white tracking-tight">
            Privacy Policy
          </h1>
          <p className="text-sm text-slate-400">
            RapidImg (Photo Compressor & Resizer) • Developer: <strong className="text-slate-200">Envalis Technologies</strong>
          </p>
          <p className="text-xs text-slate-500">Last Updated: August 15, 2026</p>
        </div>

        {/* Policy Content */}
        <div className="space-y-8 text-slate-300 leading-relaxed text-sm sm:text-base">
          
          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">1. Introduction</h2>
            <p>
              Welcome to <strong>RapidImg (Photo Compressor & Resizer)</strong>, developed by <strong>Envalis Technologies</strong> ("we", "our", or "us"). We are committed to safeguarding your privacy and ensuring your personal information and photo files remain completely secure.
            </p>
            <p>
              This Privacy Policy explains how our Android application handles data, permissions, and advertising services.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">2. On-Device Local Photo Processing</h2>
            <div className="p-5 rounded-2xl bg-slate-900/90 border border-slate-800 space-y-2">
              <div className="flex items-center gap-2 text-emerald-400 font-bold text-sm">
                <ShieldCheck className="w-5 h-5" />
                <span>Zero Server Upload Guarantee</span>
              </div>
              <p className="text-sm text-slate-300">
                All photo manipulation features — including compression, resizing, format conversion (JPG, PNG, WEBP, PDF), cropping, rotation, privacy blurring, background segmentation, and batch processing — are performed 100% locally on your mobile device. We do not transmit, upload, host, or store your photos on any remote servers.
              </p>
            </div>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">3. Information Collected by Third-Party SDKs</h2>
            <p>
              RapidImg incorporates Google Mobile Ads (AdMob) to provide free services supported by non-intrusive advertisements. Google AdMob may collect and process certain non-personally identifiable technical information, including:
            </p>
            <ul className="list-disc pl-6 space-y-2 text-slate-400">
              <li>Device Advertising Identifier (Google Advertising ID / GAID)</li>
              <li>Approximate location derived from IP address for geo-relevant ad delivery</li>
              <li>Ad interaction, impression data, and app performance diagnostics</li>
            </ul>
            <p className="pt-2">
              For detailed information regarding Google's data processing practices, please visit:{' '}
              <a
                href="https://policies.google.com/privacy"
                target="_blank"
                rel="noreferrer"
                className="text-blue-400 underline hover:text-blue-300"
              >
                Google Privacy & Terms Policy
              </a>.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">4. Device Permissions</h2>
            <p>
              To deliver core photo editing capabilities, RapidImg requests the following permissions contextually:
            </p>
            <ul className="list-disc pl-6 space-y-2 text-slate-400">
              <li>
                <strong className="text-slate-200">Photos & Media Access:</strong> Needed strictly when you choose to open your gallery to select photos for editing/compression, and when saving processed output images to your device gallery.
              </li>
            </ul>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">5. Children's Privacy</h2>
            <p>
              RapidImg does not knowingly collect or solicit personal information from children under the age of 13. Our application is designed as a general photography utility.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">6. Contact Us</h2>
            <p>
              If you have any questions, feedback, or privacy concerns regarding RapidImg, please contact the developer team at Envalis Technologies:
            </p>
            <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800 inline-block space-y-2">
              <p className="font-outfit font-bold text-white text-base">Envalis Technologies</p>
              <a
                href="mailto:envalistechnologies@gmail.com"
                className="flex items-center gap-2 text-sm font-semibold text-blue-400 hover:text-blue-300 transition-colors"
              >
                <Mail className="w-4 h-4" />
                envalistechnologies@gmail.com
              </a>
            </div>
          </section>

        </div>

      </div>
    </div>
  );
};
