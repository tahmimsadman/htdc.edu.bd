/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./index.html"],
  darkMode: "class",
  theme: {
    extend: {
      colors: {
        royal: {
          DEFAULT: "#14237A",
          deep: "#0B154D",
          night: "#060B28"
        },
        emerald: {
          htdc: "#0E7C47",
          light: "#149E5B",
          dark: "#095430"
        },
        gold: {
          DEFAULT: "#E0A526",
          rich: "#BF8A14",
          light: "#F3CE78"
        },
        crimson: {
          htdc: "#D62828"
        },
        ivory: {
          DEFAULT: "#FBF7EE",
          warm: "#F4ECDB"
        },
        midnight: {
          DEFAULT: "#070D1F",
          card: "#0E1733",
          elevated: "#142045"
        }
      },
      fontFamily: {
        serif: ["Inter", "Noto Serif Bengali", "system-ui", "sans-serif"],
        display: ["Inter", "Noto Serif Bengali", "system-ui", "sans-serif"],
        script: ["Parisienne", "cursive"],
        sans: ["Inter", "Hind Siliguri", "system-ui", "sans-serif"]
      }
    }
  }
};
