import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        canvas: "#F4F7F6",
        surface: "#FFFFFF",
        teal: {
          DEFAULT: "#0F3D42",
          hover: "#165259",
          legacy: "#0F4C5C",
        },
        mint: "#E8F1EF",
        amber: "#F4A261",
        ink: "#1A202C",
        muted: "#56677D",
        line: "#DFE8E8",
        track: "#EAF0F0",
        ringtrack: "#E4EFEC",
        good: {
          bg: "#DDF5EA",
          text: "#155B47",
          ring: "#10B981",
        },
        moderate: {
          bg: "#FFF0D9",
          text: "#79460A",
          ring: "#F59E0B",
        },
        avoid: {
          bg: "#FDE6E5",
          text: "#922D2B",
          ring: "#EF4444",
        },
      },
      borderRadius: {
        card: "16px",
        control: "12px",
        hero: "24px",
      },
      boxShadow: {
        card: "0 3px 10px rgba(22, 59, 66, 0.06)",
        elevated: "0 10px 28px rgba(15, 61, 66, 0.12)",
      },
    },
  },
  plugins: [],
};

export default config;
