import React from 'react';
import { ArrowLeft, FileText, Mail } from 'lucide-react';
import { Link } from 'react-router-dom';

export const TermsPage: React.FC = () => {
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
            <FileText className="w-3.5 h-3.5" />
            Terms of Service
          </div>
          <h1 className="font-outfit text-3xl sm:text-5xl font-extrabold text-white tracking-tight">
            Terms of Use
          </h1>
          <p className="text-sm text-slate-400">
            RapidImg (Photo Compressor & Resizer) • Developer: <strong className="text-slate-200">Envalis Technologies</strong>
          </p>
          <p className="text-xs text-slate-500">Last Updated: August 15, 2026</p>
        </div>

        {/* Terms Content */}
        <div className="space-y-8 text-slate-300 leading-relaxed text-sm sm:text-base">
          
          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">1. Acceptance of Terms</h2>
            <p>
              By downloading, installing, or using the <strong>RapidImg (Photo Compressor & Resizer)</strong> mobile application or website, you agree to be bound by these Terms of Use. If you do not agree to these terms, please do not use the application.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">2. License & Intellectual Property</h2>
            <p>
              Envalis Technologies grants you a personal, non-exclusive, non-transferable, revocable license to use RapidImg for personal or commercial image processing on your Android devices in accordance with these Terms.
            </p>
            <p>
              All software, algorithms, branding, design assets, and logos associated with RapidImg remain the intellectual property of Envalis Technologies.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">3. User Ownership & Data Responsibility</h2>
            <p>
              You retain 100% full ownership of all images, photos, and files processed using RapidImg. Envalis Technologies claims no ownership over your photos or generated files.
            </p>
            <p>
              You are solely responsible for ensuring that you have the necessary rights to compress, edit, convert, or export any photos processed through the application.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">4. Advertising & Third-Party Services</h2>
            <p>
              RapidImg incorporates Google Mobile Ads (AdMob). Advertisements displayed within the application are delivered by Google and third-party ad networks. Envalis Technologies is not responsible for the content of third-party advertisements or external links.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">5. Disclaimer of Warranties</h2>
            <p>
              RapidImg is provided on an "AS IS" and "AS AVAILABLE" basis without warranties of any kind, whether express or implied. While we strive for optimal file compression algorithms and stability, Envalis Technologies does not guarantee uninterrupted operation or zero error rates on all device configurations.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="font-outfit text-xl font-bold text-white">6. Contact Information</h2>
            <p>
              For inquiries regarding these Terms of Use, please contact Envalis Technologies at:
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
