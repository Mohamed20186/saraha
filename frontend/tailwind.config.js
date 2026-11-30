export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  darkMode: 'class',
  theme: {
    extend: {
      fontFamily: { sans: ['Inter', 'Cairo', 'system-ui', 'sans-serif'] },
      colors: {
        brand: {
          50:'#f5f3ff',100:'#ede9fe',200:'#ddd6fe',300:'#c4b5fd',400:'#a78bfa',
          500:'#8b5cf6',600:'#7c3aed',700:'#6d28d9',800:'#5b21b6',900:'#2e1065',
        },
      },
      keyframes: {
        pop: {
          '0%': { opacity: 0, transform: 'translateY(8px) scale(.98)' },
          '100%': { opacity: 1, transform: 'none' },
        },
        fadeIn: {
          '0%': { opacity: 0 }, '100%': { opacity: 1 },
        },
        riseIn: {
          '0%': { opacity: 0, transform: 'translateY(20px)' },
          '100%': { opacity: 1, transform: 'none' },
        },
        blob: {
          '0%, 100%': { transform: 'translate(0px, 0px) scale(1)' },
          '25%': { transform: 'translate(24px, -32px) scale(1.08)' },
          '50%': { transform: 'translate(-18px, 18px) scale(.94)' },
          '75%': { transform: 'translate(12px, 24px) scale(1.04)' },
        },
        gradientText: {
          '0%, 100%': { backgroundPosition: '0% 50%' },
          '50%': { backgroundPosition: '100% 50%' },
        },
        shine: {
          '0%': { backgroundPosition: '-200% center' },
          '100%': { backgroundPosition: '200% center' },
        },
        spinSlow: { to: { transform: 'rotate(360deg)' } },
      },
      animation: {
        pop: 'pop .28s ease-out both',
        'fade-in': 'fadeIn .4s ease-out both',
        'rise-in': 'riseIn .5s cubic-bezier(.22,1,.36,1) both',
        blob: 'blob 16s ease-in-out infinite',
        'gradient-text': 'gradientText 6s ease infinite',
        shine: 'shine 3s linear infinite',
        'spin-slow': 'spinSlow 8s linear infinite',
      },
    },
  },
}
