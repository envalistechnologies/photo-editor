import React, { useState, useId } from 'react';
import { Sliders, Sparkles, Image as ImageIcon, Download, CheckCircle2, Zap, Shield, ArrowRight } from 'lucide-react';

export const InteractiveCompressorDemo: React.FC = () => {
  const [quality, setQuality] = useState<number>(65);
  const [format, setFormat] = useState<string>('jpg');
  const [sampleImage, setSampleImage] = useState<string>(
    'https://images.unsplash.com/photo-1682687220063-4742bd7fd538?auto=format&fit=crop&w=1200&q=80'
  );
  const [customImageUploaded, setCustomImageUploaded] = useState<boolean>(false);
  const qualityInputId = useId();

  // Calculated simulated stats
  const originalSizeMB = customImageUploaded ? 4.85 : 3.65;
  const compressionFactor = (quality / 100) * (format === 'webp' ? 0.75 : format === 'png' ? 1.1 : 0.85);
  const calculatedSizeMB = Math.max(0.12, (originalSizeMB * compressionFactor)).toFixed(2);
  const savedPercentage = Math.round((1 - parseFloat(calculatedSizeMB) / originalSizeMB) * 100);

  const handleImageUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      const url = URL.createObjectURL(file);
      setSampleImage(url);
      setCustomImageUploaded(true);
    }
  };

  return (
    <section id="demo" className="py-20 bg-slate-950 relative overflow-hidden">
      {/* Glow background accent */}
      <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] bg-blue-600/10 rounded-full blur-[120px] pointer-events-none" />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
        
        {/* Section Heading */}
        <div className="text-center max-w-3xl mx-auto mb-12">
          <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-blue-500/10 border border-blue-500/20 text-blue-400 text-xs font-semibold uppercase tracking-wider mb-4">
            <Sparkles className="w-3.5 h-3.5" />
            Interactive Web Simulator
          </div>
          <h2 className="font-outfit text-3xl sm:text-4xl lg:text-5xl font-extrabold text-white tracking-tight">
            Experience Rapid Compression <br className="hidden sm:inline" />
            <span className="gradient-text">In Real-Time</span>
          </h2>
          <p className="mt-4 text-base sm:text-lg text-slate-400 font-inter">
            Test how our compression engine shrinks image file size by up to 90% without sacrificing crisp visual quality.
          </p>
        </div>

        {/* Simulator Container */}
        <div className="glass-card rounded-3xl border border-slate-800 p-6 sm:p-8 lg:p-10 shadow-2xl shadow-blue-950/50">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-12 items-center">
            
            {/* Left Column: Image Comparison Preview */}
            <div className="lg:col-span-7 space-y-4">
              <div className="relative aspect-video sm:aspect-[16/10] rounded-2xl overflow-hidden bg-slate-900 border border-slate-800 shadow-inner group">
                <img
                  src={sampleImage}
                  alt="Original Preview"
                  className="w-full h-full object-cover transition-all duration-300"
                  style={{
                    filter: `contrast(${100 + (100 - quality) * 0.05}%) brightness(${100 - (100 - quality) * 0.02}%)`,
                  }}
                />

                {/* Overlay Badge: Original vs Compressed */}
                <div className="absolute top-4 left-4 px-3 py-1.5 rounded-lg bg-slate-950/80 backdrop-blur-md border border-slate-800 text-xs font-semibold text-white flex items-center gap-2">
                  <span className="w-2 h-2 rounded-full bg-blue-500 animate-pulse" />
                  Live Preview Mode
                </div>

                <div className="absolute bottom-4 right-4 px-3.5 py-1.5 rounded-xl bg-emerald-500/20 backdrop-blur-md border border-emerald-500/30 text-emerald-400 text-xs font-bold flex items-center gap-1.5 shadow-lg">
                  <CheckCircle2 className="w-4 h-4" />
                  {savedPercentage}% Reduced!
                </div>
              </div>

              {/* Upload or Reset Sample Bar */}
              <div className="flex flex-wrap items-center justify-between gap-3 px-2">
                <label className="cursor-pointer inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-slate-800/80 hover:bg-slate-800 border border-slate-700 text-xs font-semibold text-slate-200 transition-colors">
                  <ImageIcon className="w-4 h-4 text-blue-400" />
                  Upload Custom Photo
                  <input
                    type="file"
                    accept="image/*"
                    onChange={handleImageUpload}
                    className="hidden"
                  />
                </label>

                {customImageUploaded && (
                  <button
                    onClick={() => {
                      setSampleImage('https://images.unsplash.com/photo-1682687220063-4742bd7fd538?auto=format&fit=crop&w=1200&q=80');
                      setCustomImageUploaded(false);
                    }}
                    className="text-xs text-slate-400 hover:text-white underline transition-colors"
                  >
                    Reset Sample Photo
                  </button>
                )}
              </div>
            </div>

            {/* Right Column: Compression Controls & Live Stats */}
            <div className="lg:col-span-5 space-y-6">
              
              {/* Live Metric Cards */}
              <div className="grid grid-cols-2 gap-4">
                <div className="p-4 rounded-2xl bg-slate-900/90 border border-slate-800/80">
                  <p className="text-xs font-medium text-slate-400">Original Size</p>
                  <p className="font-outfit text-2xl font-bold text-slate-300 mt-1">{originalSizeMB} MB</p>
                </div>
                <div className="p-4 rounded-2xl bg-blue-950/40 border border-blue-500/30">
                  <p className="text-xs font-medium text-blue-300">Compressed Size</p>
                  <p className="font-outfit text-2xl font-bold text-blue-400 mt-1">{calculatedSizeMB} MB</p>
                </div>
              </div>

              {/* Slider 1: Quality Control */}
              <div className="space-y-3 p-5 rounded-2xl bg-slate-900/60 border border-slate-800">
                <div className="flex items-center justify-between">
                  <label htmlFor={qualityInputId} className="text-sm font-semibold text-slate-200 flex items-center gap-2">
                    <Sliders className="w-4 h-4 text-blue-400" />
                    Target Compression Quality
                  </label>
                  <span className="px-2.5 py-1 rounded-lg bg-blue-500/10 text-blue-400 font-outfit font-bold text-sm">
                    {quality}%
                  </span>
                </div>
                <input
                  id={qualityInputId}
                  type="range"
                  min="10"
                  max="95"
                  value={quality}
                  onChange={(e) => setQuality(Number(e.target.value))}
                  className="w-full h-2 bg-slate-800 rounded-lg appearance-none cursor-pointer accent-blue-500"
                />
                <div className="flex justify-between text-[11px] font-medium text-slate-400 pt-1">
                  <span>Max Small File (10%)</span>
                  <span>Balanced (65%)</span>
                  <span>High Quality (95%)</span>
                </div>
              </div>

              {/* Format Selector */}
              <div className="space-y-2">
                <label className="text-xs font-semibold text-slate-400 uppercase tracking-wider">
                  Output Format
                </label>
                <div className="grid grid-cols-3 gap-2">
                  {['jpg', 'webp', 'png'].map((fmt) => (
                    <button
                      key={fmt}
                      onClick={() => setFormat(fmt)}
                      className={`py-2.5 rounded-xl text-xs font-bold font-outfit uppercase tracking-wider transition-all duration-200 border ${
                        format === fmt
                          ? 'bg-blue-600 text-white border-blue-500 shadow-md shadow-blue-600/30'
                          : 'bg-slate-900/80 text-slate-400 border-slate-800 hover:border-slate-700 hover:text-white'
                      }`}
                    >
                      .{fmt}
                    </button>
                  ))}
                </div>
              </div>

              {/* Call to Action Bar */}
              <div className="pt-2">
                <a
                  href="#download"
                  className="w-full flex items-center justify-center gap-2 py-3.5 rounded-xl font-outfit font-bold text-sm text-white bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-500 hover:to-indigo-500 shadow-xl shadow-blue-600/30 transition-all duration-300"
                >
                  Download Full Android App
                  <ArrowRight className="w-4 h-4" />
                </a>
              </div>

            </div>

          </div>
        </div>

      </div>
    </section>
  );
};
