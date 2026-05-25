/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        primary: '#005C39',
        secondary: '#C5A059',
        tertiary: '#1B4332',
        neutral: '#F4F7F5',
      }
    },
  },
  plugins: [],
}