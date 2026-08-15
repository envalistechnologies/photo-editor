import React from 'react';
import { Link } from 'react-router-dom';
import { Image, Mail, ShieldCheck, FileText, ArrowUpRight, Heart } from 'lucide-react';

export const Footer: React.FC = () => {
  return (
    <footer className="bg-slate-950 border-t border-slate-800/80 text-slate-400 font-inter">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-10 lg:gap-12">
          
          {/* Col 1: Brand Info */}
          <div className="md:col-span-1 space-y-4">
            <Link to="/" className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl bg-gradient-to-tr from-blue-600 via-indigo-600 to-purple-600 p-0.5 shadow-md shadow-blue-500/20">
                <div className="w-full h-full bg-slate-950 rounded-[10px] flex items-center justify-center">
                  <Image className="w-5 h-5 text-blue-400" />
                </div>
              </div>
              <div>
                <span className="font-outfit text-xl font-bold tracking-tight text-white">
                  Rapid<span className="text-blue-500">Img</span>
                </span>
                <p className="text-[11px] text-slate-500 font-medium">By Envalis Technologies</p>
              </div>
            </Link>

            <p className="text-sm text-slate-400 leading-relaxed">
              Professional image compression, resizing, format conversion, and editing app for Android. 100% device-side processing for ultimate privacy.
            </p>

            <div className="flex items-center gap-2 pt-2 text-xs text-slate-400">
              <ShieldCheck className="w-4 h-4 text-emerald-400" />
              <span>100% Client-Side Privacy</span>
            </div>
          </div>

          {/* Col 2: Navigation */}
          <div>
            <h4 className="font-outfit text-sm font-semibold uppercase tracking-wider text-slate-200 mb-4">
              Navigation
            </h4>
            <ul className="space-y-2.5 text-sm">
              <li>
                <Link to="/" className="hover:text-blue-400 transition-colors flex items-center gap-1">
                  Home Page
                </Link>
              </li>
              <li>
                <a href="/#features" className="hover:text-blue-400 transition-colors">
                  Key Features
                </a>
              </li>
              <li>
                <a href="/#demo" className="hover:text-blue-400 transition-colors">
                  Interactive Simulator
                </a>
              </li>
              <li>
                <Link to="/privacy" className="hover:text-blue-400 transition-colors">
                  Privacy Policy
                </Link>
              </li>
              <li>
                <Link to="/terms" className="hover:text-blue-400 transition-colors">
                  Terms of Use
                </Link>
              </li>
            </ul>
          </div>

          {/* Col 3: Photo Utilities */}
          <div>
            <h4 className="font-outfit text-sm font-semibold uppercase tracking-wider text-slate-200 mb-4">
              App Utilities
            </h4>
            <ul className="space-y-2.5 text-sm">
              <li className="hover:text-slate-300 transition-colors">Photo Compressor</li>
              <li className="hover:text-slate-300 transition-colors">Image Resizer & Crop</li>
              <li className="hover:text-slate-300 transition-colors">Format Converter (JPG/PNG/WEBP)</li>
              <li className="hover:text-slate-300 transition-colors">Image to PDF Converter</li>
              <li className="hover:text-slate-300 transition-colors">Background Removal</li>
              <li className="hover:text-slate-300 transition-colors">Privacy Region Blur</li>
            </ul>
          </div>

          {/* Col 4: Contact & Company */}
          <div className="space-y-4">
            <h4 className="font-outfit text-sm font-semibold uppercase tracking-wider text-slate-200 mb-4">
              Developer Contact
            </h4>

            <div className="p-4 rounded-2xl bg-slate-900/90 border border-slate-800 space-y-2">
              <p className="font-outfit text-sm font-bold text-white">
                Envalis Technologies
              </p>
              <p className="text-xs text-slate-400">
                Official Developer & Support Team
              </p>
              <a
                href="mailto:envalistechnologies@gmail.com"
                className="inline-flex items-center gap-2 text-xs font-semibold text-blue-400 hover:text-blue-300 transition-colors pt-1"
              >
                <Mail className="w-3.5 h-3.5" />
                envalistechnologies@gmail.com
                <ArrowUpRight className="w-3 h-3" />
              </a>
            </div>
          </div>

        </div>

        {/* Bottom Copyright Bar */}
        <div className="mt-12 pt-8 border-t border-slate-800/60 flex flex-col sm:flex-row items-center justify-between gap-4 text-xs text-slate-500">
          <p>© {new Date().getFullYear()} RapidImg by Envalis Technologies. All rights reserved.</p>
          <div className="flex items-center gap-6">
            <Link to="/privacy" className="hover:text-slate-400 transition-colors">Privacy</Link>
            <Link to="/terms" className="hover:text-slate-400 transition-colors">Terms</Link>
            <a href="mailto:envalistechnologies@gmail.com" className="hover:text-slate-400 transition-colors">Contact</a>
          </div>
        </div>
      </div>
    </footer>
  );
};
