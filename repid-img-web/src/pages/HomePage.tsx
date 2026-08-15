import React, { useState } from 'react';
import { 
  Download, 
  ShieldCheck, 
  Zap, 
  Layers, 
  FileText, 
  Scissors, 
  EyeOff, 
  Sparkles, 
  CheckCircle, 
  ChevronDown, 
  Smartphone, 
  Lock, 
  RefreshCw, 
  ArrowRight,
  Maximize2
} from 'lucide-react';
import { InteractiveCompressorDemo } from '../components/InteractiveCompressorDemo';

export const HomePage: React.FC = () => {
  const [openFaq, setOpenFaq] = useState<number | null>(0);

  const toggleFaq = (idx: number) => {
    setOpenFaq(openFaq === idx ? null : idx);
  };

  const faqs = [
    {
      q: 'Does RapidImg upload my photos to any server or cloud?',
      a: 'No! RapidImg processes your photos 100% on your Android device. Your images never leave your local storage, ensuring maximum privacy and instant offline performance.'
    },
    {
      q: 'Can I compress multiple photos at once (Batch Processing)?',
      a: 'Yes! RapidImg features a memory-safe batch processing engine that can sequentially compress, resize, format-convert, or flip dozens of photos (10, 20, 50+ images) in a single batch.'
    },
    {
      q: 'How does Image to PDF conversion work?',
      a: 'You can select multiple photos, rearrange their order, adjust page orientation, and generate a clean multi-page PDF document directly on your phone.'
    },
    {
      q: 'Is RapidImg free to use?',
      a: 'Yes, RapidImg provides essential image editing, compression, and conversion tools completely free for Android devices.'
    },
    {
      q: 'What image formats are supported?',
      a: 'RapidImg supports JPG, JPEG, PNG, WEBP, and PDF output formats.'
    }
  ];

  const features = [
    {
      icon: Zap,
      title: 'Smart Photo Compressor',
      desc: 'Shrink photo file sizes by up to 90% using quality sliders or exact target KB limits (e.g. 500 KB for online forms).'
    },
    {
      icon: Maximize2,
      title: 'Precision Image Resizer',
      desc: 'Resize photo dimensions by custom width/height, resolution presets (1080p, 720p, 4K), or percentage ratios.'
    },
    {
      icon: FileText,
      title: 'Image to PDF Converter',
      desc: 'Convert multiple photos into crisp, professional PDF documents with customizable page layouts.'
    },
    {
      icon: Scissors,
      title: 'Background Removal',
      desc: 'Instantly extract subjects from photo backgrounds using smart local segmentation technology.'
    },
    {
      icon: EyeOff,
      title: 'Privacy Region Blur',
      desc: 'Protect sensitive personal details, faces, and documents with regional or full photo blur.'
    },
    {
      icon: Layers,
      title: 'Batch Processing Engine',
      desc: 'Process 10, 20, or 50+ photos sequentially without crashing your phone or overloading memory.'
    },
    {
      icon: RefreshCw,
      title: 'Format Converter',
      desc: 'Convert images instantly between JPG, PNG, WEBP, and PDF while retaining metadata.'
    },
    {
      icon: Lock,
      title: '100% On-Device Privacy',
      desc: 'Zero cloud dependencies or server uploads. Your photos stay completely private on your phone.'
    }
  ];

  return (
    <div className="bg-slate-950 text-white font-inter">
      
      {/* 1. HERO SECTION */}
      <section className="relative pt-12 pb-24 lg:pt-20 lg:pb-32 overflow-hidden">
        {/* Background Gradients */}
        <div className="absolute top-0 left-1/2 -translate-x-1/2 w-full max-w-7xl h-[500px] bg-gradient-to-b from-blue-600/15 via-indigo-600/10 to-transparent blur-3xl pointer-events-none" />

        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <div className="text-center max-w-4xl mx-auto space-y-6">
            
            {/* Top Pill */}
            <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full glass-card border border-blue-500/30 text-blue-300 text-xs font-semibold uppercase tracking-wider shadow-lg shadow-blue-900/30">
              <ShieldCheck className="w-4 h-4 text-emerald-400" />
              <span>100% Client-Side Privacy • By Envalis Technologies</span>
            </div>

            {/* Main Headline */}
            <h1 className="font-outfit text-4xl sm:text-6xl lg:text-7xl font-extrabold tracking-tight leading-[1.1]">
              Compress & Resize Photos <br />
              <span className="gradient-text">Without Losing Quality</span>
            </h1>

            {/* Subheading */}
            <p className="text-lg sm:text-xl text-slate-300 max-w-2xl mx-auto leading-relaxed">
              The all-in-one Android utility to compress, resize, convert, crop, blur, remove backgrounds, and create PDFs — fast, private, and offline.
            </p>

            {/* CTA Buttons */}
            <div id="download" className="flex flex-col sm:flex-row items-center justify-center gap-4 pt-4">
              <a
                href="#download"
                className="w-full sm:w-auto inline-flex items-center justify-center gap-3 px-8 py-4 rounded-2xl font-outfit text-base font-bold text-white bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 hover:from-blue-500 hover:to-purple-500 shadow-2xl shadow-blue-600/40 hover:shadow-blue-600/60 transition-all duration-300 active:scale-95"
              >
                <Download className="w-5 h-5" />
                Download Android App
              </a>

              <a
                href="#demo"
                className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-7 py-4 rounded-2xl glass-card hover:bg-slate-800/80 border border-slate-700 font-outfit text-base font-semibold text-slate-200 hover:text-white transition-all duration-300"
              >
                <Sparkles className="w-5 h-5 text-blue-400" />
                Try Interactive Demo
              </a>
            </div>

            {/* App Badges Bar */}
            <div className="pt-8 flex flex-wrap items-center justify-center gap-8 text-xs font-semibold text-slate-400 border-t border-slate-800/60 max-w-2xl mx-auto">
              <div className="flex items-center gap-2">
                <CheckCircle className="w-4 h-4 text-blue-400" />
                <span>Zero Server Uploads</span>
              </div>
              <div className="flex items-center gap-2">
                <CheckCircle className="w-4 h-4 text-blue-400" />
                <span>Batch Edit 50+ Photos</span>
              </div>
              <div className="flex items-center gap-2">
                <CheckCircle className="w-4 h-4 text-blue-400" />
                <span>Target KB Compression</span>
              </div>
            </div>

          </div>

          {/* App Preview Frame Mockup */}
          <div className="mt-16 relative max-w-4xl mx-auto">
            <div className="glass-card rounded-3xl border border-slate-800 p-4 sm:p-6 shadow-2xl shadow-blue-950/80">
              <div className="bg-slate-900 rounded-2xl p-6 sm:p-8 border border-slate-800/80 grid grid-cols-1 md:grid-cols-3 gap-6">
                
                {/* Stat Card 1 */}
                <div className="p-5 rounded-2xl bg-slate-950/80 border border-slate-800 space-y-2">
                  <div className="w-10 h-10 rounded-xl bg-blue-500/10 text-blue-400 flex items-center justify-center font-bold">
                    <Zap className="w-5 h-5" />
                  </div>
                  <h4 className="font-outfit font-bold text-lg text-white">90% Size Reduction</h4>
                  <p className="text-xs text-slate-400">Shrink 5MB photos down to 400KB instantly.</p>
                </div>

                {/* Stat Card 2 */}
                <div className="p-5 rounded-2xl bg-slate-950/80 border border-slate-800 space-y-2">
                  <div className="w-10 h-10 rounded-xl bg-indigo-500/10 text-indigo-400 flex items-center justify-center font-bold">
                    <Layers className="w-5 h-5" />
                  </div>
                  <h4 className="font-outfit font-bold text-lg text-white">Sequential Batch</h4>
                  <p className="text-xs text-slate-400">Memory-safe batch queue for 10-50+ images.</p>
                </div>

                {/* Stat Card 3 */}
                <div className="p-5 rounded-2xl bg-slate-950/80 border border-slate-800 space-y-2">
                  <div className="w-10 h-10 rounded-xl bg-emerald-500/10 text-emerald-400 flex items-center justify-center font-bold">
                    <ShieldCheck className="w-5 h-5" />
                  </div>
                  <h4 className="font-outfit font-bold text-lg text-white">Device Processing</h4>
                  <p className="text-xs text-slate-400">Your original files stay safe on your phone.</p>
                </div>

              </div>
            </div>
          </div>

        </div>
      </section>

      {/* 2. INTERACTIVE DEMO SIMULATOR */}
      <InteractiveCompressorDemo />

      {/* 3. FEATURES GRID SECTION */}
      <section id="features" className="py-24 bg-slate-950 relative border-t border-slate-900">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          
          <div className="text-center max-w-3xl mx-auto mb-16">
            <h2 className="font-outfit text-3xl sm:text-4xl font-extrabold text-white tracking-tight">
              Packed With Everything You Need
            </h2>
            <p className="mt-4 text-base sm:text-lg text-slate-400">
              Powerful image utilities combined into a clean, modern, ad-supported mobile app built by Envalis Technologies.
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            {features.map((feat, idx) => {
              const IconComp = feat.icon;
              return (
                <div
                  key={idx}
                  className="glass-card rounded-2xl p-6 border border-slate-800 hover:border-blue-500/40 hover:bg-slate-900/80 transition-all duration-300 group"
                >
                  <div className="w-12 h-12 rounded-xl bg-blue-500/10 text-blue-400 flex items-center justify-center mb-5 group-hover:scale-110 transition-transform duration-300">
                    <IconComp className="w-6 h-6" />
                  </div>
                  <h3 className="font-outfit text-lg font-bold text-white mb-2">
                    {feat.title}
                  </h3>
                  <p className="text-sm text-slate-400 leading-relaxed">
                    {feat.desc}
                  </p>
                </div>
              );
            })}
          </div>

        </div>
      </section>

      {/* 4. PRIVACY SPOTLIGHT CARD */}
      <section className="py-20 bg-gradient-to-b from-slate-950 via-slate-900 to-slate-950">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="glass-card rounded-3xl p-8 sm:p-12 border border-blue-500/30 bg-gradient-to-br from-slate-900/90 to-blue-950/40 relative overflow-hidden">
            
            <div className="relative z-10 space-y-6">
              <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-emerald-500/10 border border-emerald-500/30 text-emerald-400 text-xs font-semibold uppercase tracking-wider">
                <Lock className="w-3.5 h-3.5" />
                Privacy First Design
              </div>

              <h2 className="font-outfit text-3xl sm:text-4xl font-extrabold text-white">
                Your Photos Never Leave Your Phone
              </h2>

              <p className="text-base sm:text-lg text-slate-300 leading-relaxed max-w-3xl">
                We believe your personal photos belong to you. RapidImg executes image decoding, compression algorithms, background segmentation, and PDF rendering entirely on your Android device. No external cloud servers touch your original files.
              </p>

              <div className="pt-2 flex flex-wrap gap-4 text-xs font-semibold text-slate-300">
                <div className="px-4 py-2 rounded-xl bg-slate-950/60 border border-slate-800 flex items-center gap-2">
                  <CheckCircle className="w-4 h-4 text-emerald-400" />
                  <span>0 Cloud File Uploads</span>
                </div>
                <div className="px-4 py-2 rounded-xl bg-slate-950/60 border border-slate-800 flex items-center gap-2">
                  <CheckCircle className="w-4 h-4 text-emerald-400" />
                  <span>Original Photos Kept Intact</span>
                </div>
                <div className="px-4 py-2 rounded-xl bg-slate-950/60 border border-slate-800 flex items-center gap-2">
                  <CheckCircle className="w-4 h-4 text-emerald-400" />
                  <span>Works 100% Offline</span>
                </div>
              </div>
            </div>

          </div>
        </div>
      </section>

      {/* 5. FAQ ACCORDION */}
      <section className="py-24 bg-slate-950">
        <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
          
          <div className="text-center mb-16">
            <h2 className="font-outfit text-3xl sm:text-4xl font-extrabold text-white">
              Frequently Asked Questions
            </h2>
            <p className="mt-3 text-slate-400">
              Everything you need to know about RapidImg and Envalis Technologies.
            </p>
          </div>

          <div className="space-y-4">
            {faqs.map((faq, idx) => {
              const isOpen = openFaq === idx;
              return (
                <div
                  key={idx}
                  className="glass-card rounded-2xl border border-slate-800 overflow-hidden transition-colors"
                >
                  <button
                    onClick={() => toggleFaq(idx)}
                    className="w-full p-6 text-left flex items-center justify-between gap-4 font-outfit text-base sm:text-lg font-bold text-white hover:text-blue-400 transition-colors"
                  >
                    <span>{faq.q}</span>
                    <ChevronDown
                      className={`w-5 h-5 text-slate-400 transition-transform duration-300 shrink-0 ${
                        isOpen ? 'rotate-180 text-blue-400' : ''
                      }`}
                    />
                  </button>
                  {isOpen && (
                    <div className="px-6 pb-6 text-sm text-slate-300 leading-relaxed border-t border-slate-800/60 pt-4">
                      {faq.a}
                    </div>
                  )}
                </div>
              );
            })}
          </div>

        </div>
      </section>

      {/* 6. FINAL DOWNLOAD CALL TO ACTION */}
      <section className="py-20 bg-gradient-to-t from-slate-950 via-slate-900 to-slate-950 border-t border-slate-900">
        <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 text-center space-y-6">
          <h2 className="font-outfit text-3xl sm:text-5xl font-extrabold text-white">
            Ready To Shrink & Edit Your Photos?
          </h2>
          <p className="text-slate-300 text-base sm:text-lg max-w-xl mx-auto">
            Get Photo Compressor & Resizer (RapidImg) on your Android device today.
          </p>
          <div className="pt-4">
            <a
              href="#download"
              className="inline-flex items-center gap-3 px-9 py-4 rounded-2xl font-outfit text-base font-bold text-white bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-500 hover:to-indigo-500 shadow-2xl shadow-blue-600/40 hover:shadow-blue-600/60 transition-all duration-300"
            >
              <Download className="w-5 h-5" />
              Download Android Application
            </a>
          </div>
        </div>
      </section>

    </div>
  );
};
