/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,jsx,ts,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          DEFAULT: '#005C39',
          light: '#1B4332',
          50: '#F4F7F5',
        },
        gold: {
          DEFAULT: '#C5A059',
          light: '#d4b578',
          dark: '#a8863e',
        },
        surface: '#F4F7F5',
      },
      fontFamily: {
        sans: ['"DM Sans"', 'sans-serif'],
        display: ['"Playfair Display"', 'serif'],
      },
    },
  },
  plugins: [],
};