/* eslint-disable no-unused-vars */
// The following definitions have hard-coded colors and do not use
// their var(...) counterparts. We should double-check them and fix them
// manually (e.g. the text- classes should use the text variables and not
// gray-)
const hardCodedColors = {
  ".-focus": {
    "box-shadow": "0 0 0 1px #fff, 0 0 0 3px #428fdc",
    "outline": "none"
  },
  ".focus--focus": {
    "&:focus": {
      "box-shadow": "0 0 0 1px #fff, 0 0 0 3px #428fdc",
      "outline": "none"
    }
  },
  ".-focus\\!": {
    "box-shadow": "0 0 0 1px #fff, 0 0 0 3px #428fdc !important",
    "outline": "none !important"
  },
  ".focus--focus\\!": {
    "&:focus": {
      "box-shadow": "0 0 0 1px #fff, 0 0 0 3px #428fdc !important",
      "outline": "none !important"
    }
  }
};

module.exports = Object.assign({}, hardCodedColors,{
  ".sr-only\\!": {
    "border": "0 !important",
    "clip": "rect(0, 0, 0, 0) !important",
    "height": "1px !important",
    "margin": "-1px !important",
    "overflow": "hidden !important",
    "padding": "0 !important",
    "position": "absolute !important",
    "white-space": "nowrap !important",
    "width": "1px !important"
  },
  ".sr-only-focusable": {
    "&:not(:focus)": {
      "border": "0",
      "clip": "rect(0, 0, 0, 0)",
      "height": "1px",
      "margin": "-1px",
      "overflow": "hidden",
      "padding": "0",
      "position": "absolute",
      "white-space": "nowrap",
      "width": "1px"
    }
  },
  ".sr-only-focusable\\!": {
    "&:not(:focus)": {
      "border": "0 !important",
      "clip": "rect(0, 0, 0, 0) !important",
      "height": "1px !important",
      "margin": "-1px !important",
      "overflow": "hidden !important",
      "padding": "0 !important",
      "position": "absolute !important",
      "white-space": "nowrap !important",
      "width": "1px !important"
    }
  },
  ".spin": {
    "animation": "gl-spinner-rotate 2s infinite linear"
  },
  ".spin\\!": {
    "animation": "gl-spinner-rotate 2s infinite linear !important"
  },
  ".animate-skeleton-loader": {
    "overflow": "hidden",
    "max-width": "32rem",
    "background-size": "32rem 100%",
    "background-position": "-32rem 0",
    "background-color": "var(--gray-100, #dcdcde)",
    "background-image": "linear-gradient(to right, var(--gray-100, #dcdcde) 0, var(--gray-50, #ececef) 23%, var(--gray-50, #ececef) 27%, var(--gray-100, #dcdcde) 50%)",
    "background-repeat": "no-repeat",
    "@media (prefers-reduced-motion: no-preference)": {
      "animation": "gl-keyframes-skeleton-loader 2.5s linear",
      "animation-delay": "inherit",
      "animation-iteration-count": "3"
    }
  },
  ".animate-skeleton-loader\\!": {
    "overflow": "hidden !important",
    "max-width": "32rem !important !important",
    "background-size": "32rem !important 100% !important",
    "background-position": "-32rem !important 0 !important",
    "background-color": "var(--gray-100, #dcdcde) !important",
    "background-image": "linear-gradient(to right, var(--gray-100, #dcdcde) 0, var(--gray-50, #ececef) 23%, var(--gray-50, #ececef) 27%, var(--gray-100, #dcdcde) 50%) !important",
    "background-repeat": "no-repeat !important",
    "@media (prefers-reduced-motion: no-preference)": {
      "animation": "gl-keyframes-skeleton-loader 2.5s linear !important",
      "animation-delay": "inherit !important",
      "animation-iteration-count": "3 !important"
    }
  },
  ".bg-transparent": {
    "background-color": "transparent"
  },
  ".hover-bg-transparent": {
    "&:hover": {
      "background-color": "transparent"
    }
  },
  ".bg-transparent\\!": {
    "background-color": "transparent !important"
  },
  ".hover-bg-transparent\\!": {
    "&:hover": {
      "background-color": "transparent !important"
    }
  },
  ".bg-current-color": {
    "background-color": "currentColor"
  },
  ".bg-current-color\\!": {
    "background-color": "currentColor !important"
  },
  ".bg-white\\!": {
    "background-color": "var(--white, #fff) !important"
  },
  ".bg-black\\!": {
    "background-color": "var(--black, #000) !important"
  },
  ".reset-bg": {
    "background-color": "inherit"
  },
  ".reset-bg\\!": {
    "background-color": "inherit !important"
  },
  ".bg-gray-10\\!": {
    "background-color": "var(--gray-10, #fbfafd) !important"
  },
  ".active-bg-gray-50": {
    "&:active": {
      "background-color": "var(--gray-50, #ececef)"
    }
  },
  ".focus-bg-gray-50": {
    "&:focus": {
      "background-color": "var(--gray-50, #ececef)"
    }
  },
  ".hover-bg-gray-50": {
    "&:hover": {
      "background-color": "var(--gray-50, #ececef)"
    }
  },
  ".bg-gray-50\\!": {
    "background-color": "var(--gray-50, #ececef) !important"
  },
  ".active-bg-gray-50\\!": {
    "&:active": {
      "background-color": "var(--gray-50, #ececef) !important"
    }
  },
  ".focus-bg-gray-50\\!": {
    "&:focus": {
      "background-color": "var(--gray-50, #ececef) !important"
    }
  },
  ".hover-bg-gray-50\\!": {
    "&:hover": {
      "background-color": "var(--gray-50, #ececef) !important"
    }
  },
  ".bg-gray-100\\!": {
    "background-color": "var(--gray-100, #dcdcde) !important"
  },
  ".bg-gray-200\\!": {
    "background-color": "var(--gray-200, #bfbfc3) !important"
  },
  ".bg-gray-300\\!": {
    "background-color": "var(--gray-300, #a4a3a8) !important"
  },
  ".bg-gray-400\\!": {
    "background-color": "var(--gray-400, #89888d) !important"
  },
  ".bg-gray-500\\!": {
    "background-color": "var(--gray-500, #737278) !important"
  },
  ".bg-gray-600\\!": {
    "background-color": "var(--gray-600, #626168) !important"
  },
  ".bg-gray-700\\!": {
    "background-color": "var(--gray-700, #535158) !important"
  },
  ".bg-gray-900\\!": {
    "background-color": "var(--gray-900, #333238) !important"
  },
  ".bg-gray-950\\!": {
    "background-color": "var(--gray-950, #1f1e24) !important"
  },
  ".hover-bg-blue-50": {
    "&:hover": {
      "background-color": "var(--blue-50, #e9f3fc)"
    }
  },
  ".bg-blue-50\\!": {
    "background-color": "var(--blue-50, #e9f3fc) !important"
  },
  ".hover-bg-blue-50\\!": {
    "&:hover": {
      "background-color": "var(--blue-50, #e9f3fc) !important"
    }
  },
  ".bg-blue-100\\!": {
    "background-color": "var(--blue-100, #cbe2f9) !important"
  },
  ".bg-blue-200\\!": {
    "background-color": "var(--blue-200, #9dc7f1) !important"
  },
  ".bg-blue-500\\!": {
    "background-color": "var(--blue-500, #1f75cb) !important"
  },
  ".bg-blue-600\\!": {
    "background-color": "var(--blue-600, #1068bf) !important"
  },
  ".bg-blue-700\\!": {
    "background-color": "var(--blue-700, #0b5cad) !important"
  },
  ".bg-green-50\\!": {
    "background-color": "var(--green-50, #ecf4ee) !important"
  },
  ".bg-green-100\\!": {
    "background-color": "var(--green-100, #c3e6cd) !important"
  },
  ".bg-green-200\\!": {
    "background-color": "var(--green-200, #91d4a8) !important"
  },
  ".bg-green-500\\!": {
    "background-color": "var(--green-500, #108548) !important"
  },
  ".bg-green-600\\!": {
    "background-color": "var(--green-600, #217645) !important"
  },
  ".bg-green-700\\!": {
    "background-color": "var(--green-700, #24663b) !important"
  },
  ".bg-theme-green-100\\!": {
    "background-color": "var(--theme-green-100, #b1d6b5) !important"
  },
  ".bg-orange-50\\!": {
    "background-color": "var(--orange-50, #fdf1dd) !important"
  },
  ".bg-orange-100\\!": {
    "background-color": "var(--orange-100, #f5d9a8) !important"
  },
  ".bg-orange-200\\!": {
    "background-color": "var(--orange-200, #e9be74) !important"
  },
  ".bg-orange-500\\!": {
    "background-color": "var(--orange-500, #ab6100) !important"
  },
  ".bg-orange-600\\!": {
    "background-color": "var(--orange-600, #9e5400) !important"
  },
  ".bg-orange-700\\!": {
    "background-color": "var(--orange-700, #8f4700) !important"
  },
  ".bg-purple-50\\!": {
    "background-color": "var(--purple-50, #f4f0ff) !important"
  },
  ".bg-purple-500\\!": {
    "background-color": "var(--purple-500, #7b58cf) !important"
  },
  ".bg-purple-800\\!": {
    "background-color": "var(--purple-800, #453894) !important"
  },
  ".bg-red-50\\!": {
    "background-color": "var(--red-50, #fcf1ef) !important"
  },
  ".bg-red-100\\!": {
    "background-color": "var(--red-100, #fdd4cd) !important"
  },
  ".bg-red-200\\!": {
    "background-color": "var(--red-200, #fcb5aa) !important"
  },
  ".bg-red-500\\!": {
    "background-color": "var(--red-500, #dd2b0e) !important"
  },
  ".bg-red-600\\!": {
    "background-color": "var(--red-600, #c91c00) !important"
  },
  ".bg-red-700\\!": {
    "background-color": "var(--red-700, #ae1800) !important"
  },
  ".bg-t-gray-a-08": {
    "background-color": "var(--t-gray-a-08, #1f1e2414)"
  },
  ".hover-bg-t-gray-a-08": {
    "&:hover": {
      "background-color": "var(--t-gray-a-08, #1f1e2414)"
    }
  },
  ".focus-bg-t-gray-a-08": {
    "&:focus": {
      "background-color": "var(--t-gray-a-08, #1f1e2414)"
    }
  },
  ".active-bg-t-gray-a-08": {
    "&:active": {
      "background-color": "var(--t-gray-a-08, #1f1e2414)"
    }
  },
  ".bg-t-gray-a-08\\!": {
    "background-color": "var(--t-gray-a-08, #1f1e2414) !important"
  },
  ".hover-bg-t-gray-a-08\\!": {
    "&:hover": {
      "background-color": "var(--t-gray-a-08, #1f1e2414) !important"
    }
  },
  ".focus-bg-t-gray-a-08\\!": {
    "&:focus": {
      "background-color": "var(--t-gray-a-08, #1f1e2414) !important"
    }
  },
  ".active-bg-t-gray-a-08\\!": {
    "&:active": {
      "background-color": "var(--t-gray-a-08, #1f1e2414) !important"
    }
  },
  ".bg-theme-indigo-50\\!": {
    "background-color": "var(--theme-indigo-50, #f1f1ff) !important"
  },
  ".bg-theme-indigo-500\\!": {
    "background-color": "var(--theme-indigo-500, #6666c4) !important"
  },
  ".bg-theme-indigo-700\\!": {
    "background-color": "var(--theme-indigo-700, #41419f) !important"
  },
  ".bg-theme-indigo-900\\!": {
    "background-color": "var(--theme-indigo-900, #222261) !important"
  },
  ".bg-theme-blue-500\\!": {
    "background-color": "var(--theme-blue-500, #4977a5) !important"
  },
  ".bg-theme-blue-700\\!": {
    "background-color": "var(--theme-blue-700, #235180) !important"
  },
  ".bg-theme-blue-900\\!": {
    "background-color": "var(--theme-blue-900, #0b2640) !important"
  },
  ".bg-theme-green-500\\!": {
    "background-color": "var(--theme-green-500, #308258) !important"
  },
  ".bg-theme-green-700\\!": {
    "background-color": "var(--theme-green-700, #1b653f) !important"
  },
  ".bg-theme-green-900\\!": {
    "background-color": "var(--theme-green-900, #0e4328) !important"
  },
  ".bg-theme-red-500\\!": {
    "background-color": "var(--theme-red-500, #ad4a3b) !important"
  },
  ".bg-theme-red-700\\!": {
    "background-color": "var(--theme-red-700, #8f2110) !important"
  },
  ".bg-theme-red-900\\!": {
    "background-color": "var(--theme-red-900, #580d02) !important"
  },
  ".bg-data-viz-blue-500": {
    "background-color": "var(--data-viz-blue-500, #617ae2)"
  },
  ".bg-data-viz-blue-500\\!": {
    "background-color": "var(--data-viz-blue-500, #617ae2) !important"
  },
  ".bg-data-viz-blue-600": {
    "background-color": "var(--data-viz-blue-600, #4e65cd)"
  },
  ".bg-data-viz-blue-600\\!": {
    "background-color": "var(--data-viz-blue-600, #4e65cd) !important"
  },
  ".bg-data-viz-blue-700": {
    "background-color": "var(--data-viz-blue-700, #3f51ae)"
  },
  ".bg-data-viz-blue-700\\!": {
    "background-color": "var(--data-viz-blue-700, #3f51ae) !important"
  },
  ".bg-data-viz-blue-800": {
    "background-color": "var(--data-viz-blue-800, #374291)"
  },
  ".bg-data-viz-blue-800\\!": {
    "background-color": "var(--data-viz-blue-800, #374291) !important"
  },
  ".bg-data-viz-blue-900": {
    "background-color": "var(--data-viz-blue-900, #303470)"
  },
  ".bg-data-viz-blue-900\\!": {
    "background-color": "var(--data-viz-blue-900, #303470) !important"
  },
  ".bg-data-viz-blue-950": {
    "background-color": "var(--data-viz-blue-950, #2a2b59)"
  },
  ".bg-data-viz-blue-950\\!": {
    "background-color": "var(--data-viz-blue-950, #2a2b59) !important"
  },
  ".bg-data-viz-orange-500": {
    "background-color": "var(--data-viz-orange-500, #c95d2e)"
  },
  ".bg-data-viz-orange-500\\!": {
    "background-color": "var(--data-viz-orange-500, #c95d2e) !important"
  },
  ".bg-data-viz-orange-600": {
    "background-color": "var(--data-viz-orange-600, #b14f18)"
  },
  ".bg-data-viz-orange-600\\!": {
    "background-color": "var(--data-viz-orange-600, #b14f18) !important"
  },
  ".bg-data-viz-orange-700": {
    "background-color": "var(--data-viz-orange-700, #92430a)"
  },
  ".bg-data-viz-orange-700\\!": {
    "background-color": "var(--data-viz-orange-700, #92430a) !important"
  },
  ".bg-data-viz-orange-800": {
    "background-color": "var(--data-viz-orange-800, #6f3500)"
  },
  ".bg-data-viz-orange-800\\!": {
    "background-color": "var(--data-viz-orange-800, #6f3500) !important"
  },
  ".bg-data-viz-orange-900": {
    "background-color": "var(--data-viz-orange-900, #5e2f05)"
  },
  ".bg-data-viz-orange-900\\!": {
    "background-color": "var(--data-viz-orange-900, #5e2f05) !important"
  },
  ".bg-data-viz-orange-950": {
    "background-color": "var(--data-viz-orange-950, #4b2707)"
  },
  ".bg-data-viz-orange-950\\!": {
    "background-color": "var(--data-viz-orange-950, #4b2707) !important"
  },
  ".bg-data-viz-aqua-500": {
    "background-color": "var(--data-viz-aqua-500, #0090b1)"
  },
  ".bg-data-viz-aqua-500\\!": {
    "background-color": "var(--data-viz-aqua-500, #0090b1) !important"
  },
  ".bg-data-viz-aqua-600": {
    "background-color": "var(--data-viz-aqua-600, #007b9b)"
  },
  ".bg-data-viz-aqua-600\\!": {
    "background-color": "var(--data-viz-aqua-600, #007b9b) !important"
  },
  ".bg-data-viz-aqua-700": {
    "background-color": "var(--data-viz-aqua-700, #006381)"
  },
  ".bg-data-viz-aqua-700\\!": {
    "background-color": "var(--data-viz-aqua-700, #006381) !important"
  },
  ".bg-data-viz-aqua-800": {
    "background-color": "var(--data-viz-aqua-800, #00516c)"
  },
  ".bg-data-viz-aqua-800\\!": {
    "background-color": "var(--data-viz-aqua-800, #00516c) !important"
  },
  ".bg-data-viz-aqua-900": {
    "background-color": "var(--data-viz-aqua-900, #004059)"
  },
  ".bg-data-viz-aqua-900\\!": {
    "background-color": "var(--data-viz-aqua-900, #004059) !important"
  },
  ".bg-data-viz-aqua-950": {
    "background-color": "var(--data-viz-aqua-950, #00344b)"
  },
  ".bg-data-viz-aqua-950\\!": {
    "background-color": "var(--data-viz-aqua-950, #00344b) !important"
  },
  ".bg-data-viz-green-500": {
    "background-color": "var(--data-viz-green-500, #619025)"
  },
  ".bg-data-viz-green-500\\!": {
    "background-color": "var(--data-viz-green-500, #619025) !important"
  },
  ".bg-data-viz-green-600": {
    "background-color": "var(--data-viz-green-600, #4e7f0e)"
  },
  ".bg-data-viz-green-600\\!": {
    "background-color": "var(--data-viz-green-600, #4e7f0e) !important"
  },
  ".bg-data-viz-green-700": {
    "background-color": "var(--data-viz-green-700, #366800)"
  },
  ".bg-data-viz-green-700\\!": {
    "background-color": "var(--data-viz-green-700, #366800) !important"
  },
  ".bg-data-viz-green-800": {
    "background-color": "var(--data-viz-green-800, #275600)"
  },
  ".bg-data-viz-green-800\\!": {
    "background-color": "var(--data-viz-green-800, #275600) !important"
  },
  ".bg-data-viz-green-900": {
    "background-color": "var(--data-viz-green-900, #1a4500)"
  },
  ".bg-data-viz-green-900\\!": {
    "background-color": "var(--data-viz-green-900, #1a4500) !important"
  },
  ".bg-data-viz-green-950": {
    "background-color": "var(--data-viz-green-950, #133a03)"
  },
  ".bg-data-viz-green-950\\!": {
    "background-color": "var(--data-viz-green-950, #133a03) !important"
  },
  ".bg-data-viz-magenta-500": {
    "background-color": "var(--data-viz-magenta-500, #cf4d81)"
  },
  ".bg-data-viz-magenta-500\\!": {
    "background-color": "var(--data-viz-magenta-500, #cf4d81) !important"
  },
  ".bg-data-viz-magenta-600": {
    "background-color": "var(--data-viz-magenta-600, #b93d71)"
  },
  ".bg-data-viz-magenta-600\\!": {
    "background-color": "var(--data-viz-magenta-600, #b93d71) !important"
  },
  ".bg-data-viz-magenta-700": {
    "background-color": "var(--data-viz-magenta-700, #9a2e5d)"
  },
  ".bg-data-viz-magenta-700\\!": {
    "background-color": "var(--data-viz-magenta-700, #9a2e5d) !important"
  },
  ".bg-data-viz-magenta-800": {
    "background-color": "var(--data-viz-magenta-800, #7c214f)"
  },
  ".bg-data-viz-magenta-800\\!": {
    "background-color": "var(--data-viz-magenta-800, #7c214f) !important"
  },
  ".bg-data-viz-magenta-900": {
    "background-color": "var(--data-viz-magenta-900, #661e3a)"
  },
  ".bg-data-viz-magenta-900\\!": {
    "background-color": "var(--data-viz-magenta-900, #661e3a) !important"
  },
  ".bg-data-viz-magenta-950": {
    "background-color": "var(--data-viz-magenta-950, #541d31)"
  },
  ".bg-data-viz-magenta-950\\!": {
    "background-color": "var(--data-viz-magenta-950, #541d31) !important"
  },
  ".bg-none": {
    "background": "none"
  },
  ".bg-none\\!": {
    "background": "none !important"
  },
  ".bg-center\\!": {
    "background-position": "center !important"
  },
  ".bg-size-100p": {
    "background-size": "100% 100%"
  },
  ".bg-size-100p\\!": {
    "background-size": "100% 100% !important"
  },
  ".bg-size-cover": {
    "background-size": "cover"
  },
  ".bg-size-cover\\!": {
    "background-size": "cover !important"
  },
  ".bg-no-repeat\\!": {
    "background-repeat": "no-repeat !important"
  },
  ".bg-chevron-left": {
    "background-image": "url('data:image/svg+xml;utf8,<svg viewBox=\"0 0 16 16\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\"><path fill-rule=\"evenodd\" d=\"M5.293 7.293a1 1 0 0 0 0 1.414l3 3a1 1 0 0 0 1.414-1.414L7.414 8l2.293-2.293a1 1 0 0 0-1.414-1.414l-3 3z\"/></svg>')"
  },
  ".bg-chevron-left\\!": {
    "background-image": "url('data:image/svg+xml;utf8,<svg viewBox=\"0 0 16 16\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\"><path fill-rule=\"evenodd\" d=\"M5.293 7.293a1 1 0 0 0 0 1.414l3 3a1 1 0 0 0 1.414-1.414L7.414 8l2.293-2.293a1 1 0 0 0-1.414-1.414l-3 3z\"/></svg>') !important"
  },
  ".bg-chevron-right": {
    "background-image": "url('data:image/svg+xml;utf8,<svg viewBox=\"0 0 16 16\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\"><path fill-rule=\"evenodd\" d=\"M10.707 7.293a1 1 0 0 1 0 1.414l-3 3a1 1 0 0 1-1.414-1.414L8.586 8 6.293 5.707a1 1 0 0 1 1.414-1.414l3 3z\"/></svg>')"
  },
  ".bg-chevron-right\\!": {
    "background-image": "url('data:image/svg+xml;utf8,<svg viewBox=\"0 0 16 16\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\"><path fill-rule=\"evenodd\" d=\"M10.707 7.293a1 1 0 0 1 0 1.414l-3 3a1 1 0 0 1-1.414-1.414L8.586 8 6.293 5.707a1 1 0 0 1 1.414-1.414l3 3z\"/></svg>') !important"
  },
  ".bg-chevron-down": {
    "background-image": "url('data:image/svg+xml;utf8,<svg viewBox=\"0 0 16 16\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\"><path fill-rule=\"evenodd\" d=\"M7.293 10.707a1 1 0 0 0 1.414 0l3-3a1 1 0 0 0-1.414-1.414L8 8.586 5.707 6.293a1 1 0 0 0-1.414 1.414l3 3z\"/></svg>')"
  },
  ".bg-chevron-down\\!": {
    "background-image": "url('data:image/svg+xml;utf8,<svg viewBox=\"0 0 16 16\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\"><path fill-rule=\"evenodd\" d=\"M7.293 10.707a1 1 0 0 0 1.414 0l3-3a1 1 0 0 0-1.414-1.414L8 8.586 5.707 6.293a1 1 0 0 0-1.414 1.414l3 3z\"/></svg>') !important"
  },
  ".backdrop-filter-blur-1": {
    "backdrop-filter": "blur(0.125rem)"
  },
  ".backdrop-filter-blur-1\\!": {
    "backdrop-filter": "blur(0.125rem) !important"
  },
  ".border": {
    "border": "solid 1px var(--border-color, #dcdcde)"
  },
  ".border\\!": {
    "border": "solid 1px var(--border-color, #dcdcde) !important"
  },
  ".border-t": {
    "border-top": "solid 1px var(--border-color, #dcdcde)"
  },
  ".border-t\\!": {
    "border-top": "solid 1px var(--border-color, #dcdcde) !important"
  },
  ".border-b": {
    "border-bottom": "solid 1px var(--border-color, #dcdcde)"
  },
  ".border-b\\!": {
    "border-bottom": "solid 1px var(--border-color, #dcdcde) !important"
  },
  ".border-l": {
    "border-left": "solid 1px var(--border-color, #dcdcde)"
  },
  ".border-l\\!": {
    "border-left": "solid 1px var(--border-color, #dcdcde) !important"
  },
  ".border-r": {
    "border-right": "solid 1px var(--border-color, #dcdcde)"
  },
  ".border-r\\!": {
    "border-right": "solid 1px var(--border-color, #dcdcde) !important"
  },
  ".border-none\\!": {
    "border-style": "none !important"
  },
  ".border-t-none": {
    "border-top-style": "none"
  },
  ".border-t-none\\!": {
    "border-top-style": "none !important"
  },
  ".border-solid\\!": {
    "border-style": "solid !important"
  },
  ".hover-border-dashed": {
    "&:hover": {
      "border-style": "dashed"
    }
  },
  ".border-dashed\\!": {
    "border-style": "dashed !important"
  },
  ".hover-border-dashed\\!": {
    "&:hover": {
      "border-style": "dashed !important"
    }
  },
  ".hover-border-dotted": {
    "&:hover": {
      "border-style": "dotted"
    }
  },
  ".border-dotted\\!": {
    "border-style": "dotted !important"
  },
  ".hover-border-dotted\\!": {
    "&:hover": {
      "border-style": "dotted !important"
    }
  },
  ".border-t-solid": {
    "border-top-style": "solid"
  },
  ".hover-border-t-solid": {
    "&:hover": {
      "border-top-style": "solid"
    }
  },
  ".border-t-solid\\!": {
    "border-top-style": "solid !important"
  },
  ".hover-border-t-solid\\!": {
    "&:hover": {
      "border-top-style": "solid !important"
    }
  },
  ".border-t-double": {
    "border-top-style": "double"
  },
  ".border-t-double\\!": {
    "border-top-style": "double !important"
  },
  ".border-r-solid": {
    "border-right-style": "solid"
  },
  ".border-r-solid\\!": {
    "border-right-style": "solid !important"
  },
  ".border-b-solid": {
    "border-bottom-style": "solid"
  },
  ".hover-border-b-solid": {
    "&:hover": {
      "border-bottom-style": "solid"
    }
  },
  ".border-b-solid\\!": {
    "border-bottom-style": "solid !important"
  },
  ".hover-border-b-solid\\!": {
    "&:hover": {
      "border-bottom-style": "solid !important"
    }
  },
  ".border-b-initial": {
    "border-bottom-style": "initial"
  },
  ".border-b-initial\\!": {
    "border-bottom-style": "initial !important"
  },
  ".border-l-solid": {
    "border-left-style": "solid"
  },
  ".border-l-solid\\!": {
    "border-left-style": "solid !important"
  },
  ".border-l-none": {
    "border-left-style": "none"
  },
  ".border-l-none\\!": {
    "border-left-style": "none !important"
  },
  ".border-r-none": {
    "border-right-style": "none"
  },
  ".border-r-none\\!": {
    "border-right-style": "none !important"
  },
  ".md-border-l-solid": {
    "@media (min-width: 768px)": {
      "border-left-style": "solid"
    }
  },
  ".md-border-l-solid\\!": {
    "@media (min-width: 768px)": {
      "border-left-style": "solid !important"
    }
  },
  ".border-white\\!": {
    "border-color": "var(--white, #fff) !important"
  },
  ".border-transparent": {
    "border-color": "transparent"
  },
  ".border-transparent\\!": {
    "border-color": "transparent !important"
  },
  ".border-t-transparent": {
    "border-top-color": "transparent"
  },
  ".border-t-transparent\\!": {
    "border-top-color": "transparent !important"
  },
  ".border-r-transparent": {
    "border-right-color": "transparent"
  },
  ".border-r-transparent\\!": {
    "border-right-color": "transparent !important"
  },
  ".border-b-transparent": {
    "border-bottom-color": "transparent"
  },
  ".border-b-transparent\\!": {
    "border-bottom-color": "transparent !important"
  },
  ".border-l-transparent": {
    "border-left-color": "transparent"
  },
  ".border-l-transparent\\!": {
    "border-left-color": "transparent !important"
  },
  ".border-gray-10\\!": {
    "border-color": "var(--gray-10, #fbfafd) !important"
  },
  ".border-gray-50\\!": {
    "border-color": "var(--gray-50, #ececef) !important"
  },
  ".hover-border-gray-100": {
    "&:hover": {
      "border-color": "var(--gray-100, #dcdcde)"
    }
  },
  ".border-gray-100\\!": {
    "border-color": "var(--gray-100, #dcdcde) !important"
  },
  ".hover-border-gray-100\\!": {
    "&:hover": {
      "border-color": "var(--gray-100, #dcdcde) !important"
    }
  },
  ".active-border-gray-200": {
    "&:active": {
      "border-color": "var(--gray-200, #bfbfc3)"
    }
  },
  ".focus-border-gray-200": {
    "&:focus": {
      "border-color": "var(--gray-200, #bfbfc3)"
    }
  },
  ".hover-border-gray-200": {
    "&:hover": {
      "border-color": "var(--gray-200, #bfbfc3)"
    }
  },
  ".border-gray-200\\!": {
    "border-color": "var(--gray-200, #bfbfc3) !important"
  },
  ".active-border-gray-200\\!": {
    "&:active": {
      "border-color": "var(--gray-200, #bfbfc3) !important"
    }
  },
  ".focus-border-gray-200\\!": {
    "&:focus": {
      "border-color": "var(--gray-200, #bfbfc3) !important"
    }
  },
  ".hover-border-gray-200\\!": {
    "&:hover": {
      "border-color": "var(--gray-200, #bfbfc3) !important"
    }
  },
  ".border-gray-300\\!": {
    "border-color": "var(--gray-300, #a4a3a8) !important"
  },
  ".border-gray-400\\!": {
    "border-color": "var(--gray-400, #89888d) !important"
  },
  ".border-gray-500\\!": {
    "border-color": "var(--gray-500, #737278) !important"
  },
  ".border-red-500\\!": {
    "border-color": "var(--red-500, #dd2b0e) !important"
  },
  ".border-orange-500\\!": {
    "border-color": "var(--orange-500, #ab6100) !important"
  },
  ".border-green-500\\!": {
    "border-color": "var(--green-500, #108548) !important"
  },
  ".hover-border-blue-200": {
    "&:hover": {
      "border-color": "var(--blue-200, #9dc7f1)"
    }
  },
  ".border-blue-200\\!": {
    "border-color": "var(--blue-200, #9dc7f1) !important"
  },
  ".hover-border-blue-200\\!": {
    "&:hover": {
      "border-color": "var(--blue-200, #9dc7f1) !important"
    }
  },
  ".border-blue-300\\!": {
    "border-color": "var(--blue-300, #63a6e9) !important"
  },
  ".border-blue-500\\!": {
    "border-color": "var(--blue-500, #1f75cb) !important"
  },
  ".border-blue-600\\!": {
    "border-color": "var(--blue-600, #1068bf) !important"
  },
  ".border-blue-700\\!": {
    "border-color": "var(--blue-700, #0b5cad) !important"
  },
  ".border-purple-300\\!": {
    "border-color": "var(--purple-300, #ac93e6) !important"
  },
  ".border-purple-500\\!": {
    "border-color": "var(--purple-500, #7b58cf) !important"
  },
  ".border-purple-700\\!": {
    "border-color": "var(--purple-700, #5943b6) !important"
  },
  ".border-gray-a-08": {
    "border-color": "var(--t-gray-a-08, #1f1e2414)"
  },
  ".border-gray-a-08\\!": {
    "border-color": "var(--t-gray-a-08, #1f1e2414) !important"
  },
  ".border-gray-a-24": {
    "border-color": "var(--t-gray-a-24, #1f1e243d)"
  },
  ".border-gray-a-24\\!": {
    "border-color": "var(--t-gray-a-24, #1f1e243d) !important"
  },
  ".border-t-gray-100\\!": {
    "border-top-color": "var(--gray-100, #dcdcde) !important"
  },
  ".border-t-gray-200\\!": {
    "border-top-color": "var(--gray-200, #bfbfc3) !important"
  },
  ".border-r-gray-100\\!": {
    "border-right-color": "var(--gray-100, #dcdcde) !important"
  },
  ".border-r-gray-200\\!": {
    "border-right-color": "var(--gray-200, #bfbfc3) !important"
  },
  ".border-b-gray-10\\!": {
    "border-bottom-color": "var(--gray-10, #fbfafd) !important"
  },
  ".border-b-gray-50\\!": {
    "border-bottom-color": "var(--gray-50, #ececef) !important"
  },
  ".border-b-gray-100\\!": {
    "border-bottom-color": "var(--gray-100, #dcdcde) !important"
  },
  ".border-b-gray-200\\!": {
    "border-bottom-color": "var(--gray-200, #bfbfc3) !important"
  },
  ".border-l-gray-50\\!": {
    "border-left-color": "var(--gray-50, #ececef) !important"
  },
  ".border-l-gray-100\\!": {
    "border-left-color": "var(--gray-100, #dcdcde) !important"
  },
  ".border-l-gray-200\\!": {
    "border-left-color": "var(--gray-200, #bfbfc3) !important"
  },
  ".border-l-gray-500\\!": {
    "border-left-color": "var(--gray-500, #737278) !important"
  },
  ".border-t-blue-600\\!": {
    "border-top-color": "var(--blue-600, #1068bf) !important"
  },
  ".border-r-blue-600\\!": {
    "border-right-color": "var(--blue-600, #1068bf) !important"
  },
  ".border-b-blue-600\\!": {
    "border-bottom-color": "var(--blue-600, #1068bf) !important"
  },
  ".border-l-blue-600\\!": {
    "border-left-color": "var(--blue-600, #1068bf) !important"
  },
  ".border-t-red-500\\!": {
    "border-top-color": "var(--red-500, #dd2b0e) !important"
  },
  ".border-0": {
    "border-width": "0"
  },
  ".border-0\\!": {
    "border-width": "0 !important"
  },
  ".border-t-0": {
    "border-top-width": "0"
  },
  ".border-t-0\\!": {
    "border-top-width": "0 !important"
  },
  ".border-b-0": {
    "border-bottom-width": "0"
  },
  ".border-b-0\\!": {
    "border-bottom-width": "0 !important"
  },
  ".border-l-0": {
    "border-left-width": "0"
  },
  ".border-l-0\\!": {
    "border-left-width": "0 !important"
  },
  ".border-r-0": {
    "border-right-width": "0"
  },
  ".border-r-0\\!": {
    "border-right-width": "0 !important"
  },
  ".border-1": {
    "border-width": "1px"
  },
  ".border-1\\!": {
    "border-width": "1px !important"
  },
  ".border-2": {
    "border-width": "2px"
  },
  ".border-2\\!": {
    "border-width": "2px !important"
  },
  ".border-3": {
    "border-width": "3px"
  },
  ".border-3\\!": {
    "border-width": "3px !important"
  },
  ".border-4": {
    "border-width": "4px"
  },
  ".border-4\\!": {
    "border-width": "4px !important"
  },
  ".border-8": {
    "border-width": "8px"
  },
  ".border-8\\!": {
    "border-width": "8px !important"
  },
  ".border-t-1": {
    "border-top-width": "1px"
  },
  ".border-t-1\\!": {
    "border-top-width": "1px !important"
  },
  ".border-b-1": {
    "border-bottom-width": "1px"
  },
  ".border-b-1\\!": {
    "border-bottom-width": "1px !important"
  },
  ".border-l-1": {
    "border-left-width": "1px"
  },
  ".border-l-1\\!": {
    "border-left-width": "1px !important"
  },
  ".border-l-4": {
    "border-left-width": "4px"
  },
  ".border-l-4\\!": {
    "border-left-width": "4px !important"
  },
  ".border-r-1": {
    "border-right-width": "1px"
  },
  ".border-r-1\\!": {
    "border-right-width": "1px !important"
  },
  ".border-t-2": {
    "border-top-width": "2px"
  },
  ".border-t-2\\!": {
    "border-top-width": "2px !important"
  },
  ".border-b-2": {
    "border-bottom-width": "2px"
  },
  ".border-b-2\\!": {
    "border-bottom-width": "2px !important"
  },
  ".border-r-2": {
    "border-right-width": "2px"
  },
  ".border-r-2\\!": {
    "border-right-width": "2px !important"
  },
  ".border-top-0": {
    "border-top": "0"
  },
  ".border-top-0\\!": {
    "border-top": "0 !important"
  },
  ".border-right-0": {
    "border-right": "0"
  },
  ".border-right-0\\!": {
    "border-right": "0 !important"
  },
  ".border-bottom-0": {
    "border-bottom": "0"
  },
  ".border-bottom-0\\!": {
    "border-bottom": "0 !important"
  },
  ".border-left-0": {
    "border-left": "0"
  },
  ".border-left-0\\!": {
    "border-left": "0 !important"
  },
  ".rounded-0": {
    "border-radius": "0"
  },
  ".rounded-0\\!": {
    "border-radius": "0 !important"
  },
  ".rounded-6": {
    "border-radius": "1.5rem"
  },
  ".rounded-6\\!": {
    "border-radius": "1.5rem !important"
  },
  ".rounded-7": {
    "border-radius": "2rem"
  },
  ".rounded-7\\!": {
    "border-radius": "2rem !important"
  },
  ".rounded-base": {
    "border-radius": "0.25rem"
  },
  ".hover-rounded-base": {
    "&:hover": {
      "border-radius": "0.25rem"
    }
  },
  ".rounded-base\\!": {
    "border-radius": "0.25rem !important"
  },
  ".hover-rounded-base\\!": {
    "&:hover": {
      "border-radius": "0.25rem !important"
    }
  },
  ".rounded-full\\!": {
    "border-radius": "50% !important"
  },
  ".rounded-small": {
    "border-radius": "0.125rem"
  },
  ".rounded-small\\!": {
    "border-radius": "0.125rem !important"
  },
  ".rounded-lg\\!": {
    "border-radius": "0.5rem !important"
  },
  ".rounded-pill": {
    "border-radius": "0.75rem"
  },
  ".rounded-pill\\!": {
    "border-radius": "0.75rem !important"
  },
  ".rounded-left-none": {
    "border-top-left-radius": "0",
    "border-bottom-left-radius": "0"
  },
  ".rounded-left-none\\!": {
    "border-top-left-radius": "0 !important",
    "border-bottom-left-radius": "0 !important"
  },
  ".rounded-left-base": {
    "border-top-left-radius": "0.25rem",
    "border-bottom-left-radius": "0.25rem"
  },
  ".rounded-left-base\\!": {
    "border-top-left-radius": "0.25rem !important",
    "border-bottom-left-radius": "0.25rem !important"
  },
  ".rounded-top-left-base": {
    "border-top-left-radius": "0.25rem"
  },
  ".rounded-top-left-base\\!": {
    "border-top-left-radius": "0.25rem !important"
  },
  ".rounded-top-left-none": {
    "border-top-left-radius": "0"
  },
  ".rounded-top-left-none\\!": {
    "border-top-left-radius": "0 !important"
  },
  ".rounded-top-right-base": {
    "border-top-right-radius": "0.25rem"
  },
  ".rounded-top-right-base\\!": {
    "border-top-right-radius": "0.25rem !important"
  },
  ".rounded-top-right-none": {
    "border-top-right-radius": "0"
  },
  ".rounded-top-right-none\\!": {
    "border-top-right-radius": "0 !important"
  },
  ".rounded-right-none": {
    "border-top-right-radius": "0",
    "border-bottom-right-radius": "0"
  },
  ".rounded-right-none\\!": {
    "border-top-right-radius": "0 !important",
    "border-bottom-right-radius": "0 !important"
  },
  ".rounded-top-base": {
    "border-top-left-radius": "0.25rem",
    "border-top-right-radius": "0.25rem"
  },
  ".rounded-top-base\\!": {
    "border-top-left-radius": "0.25rem !important",
    "border-top-right-radius": "0.25rem !important"
  },
  ".rounded-bottom-left-small": {
    "border-bottom-left-radius": "0.125rem"
  },
  ".rounded-bottom-left-small\\!": {
    "border-bottom-left-radius": "0.125rem !important"
  },
  ".rounded-bottom-left-base": {
    "border-bottom-left-radius": "0.25rem"
  },
  ".rounded-bottom-left-base\\!": {
    "border-bottom-left-radius": "0.25rem !important"
  },
  ".rounded-bottom-left-large": {
    "border-bottom-left-radius": "0.5rem"
  },
  ".rounded-bottom-left-large\\!": {
    "border-bottom-left-radius": "0.5rem !important"
  },
  ".rounded-bottom-left-none": {
    "border-bottom-left-radius": "0"
  },
  ".rounded-bottom-left-none\\!": {
    "border-bottom-left-radius": "0 !important"
  },
  ".rounded-bottom-right-small": {
    "border-bottom-right-radius": "0.125rem"
  },
  ".rounded-bottom-right-small\\!": {
    "border-bottom-right-radius": "0.125rem !important"
  },
  ".rounded-bottom-right-base": {
    "border-bottom-right-radius": "0.25rem"
  },
  ".rounded-bottom-right-base\\!": {
    "border-bottom-right-radius": "0.25rem !important"
  },
  ".rounded-bottom-right-large": {
    "border-bottom-right-radius": "0.5rem"
  },
  ".rounded-bottom-right-large\\!": {
    "border-bottom-right-radius": "0.5rem !important"
  },
  ".rounded-bottom-right-none": {
    "border-bottom-right-radius": "0"
  },
  ".rounded-bottom-right-none\\!": {
    "border-bottom-right-radius": "0 !important"
  },
  ".rounded-bottom-base": {
    "border-bottom-left-radius": "0.25rem",
    "border-bottom-right-radius": "0.25rem"
  },
  ".rounded-bottom-base\\!": {
    "border-bottom-left-radius": "0.25rem !important",
    "border-bottom-right-radius": "0.25rem !important"
  },
  ".rounded-top-left-small": {
    "border-top-left-radius": "0.125rem"
  },
  ".rounded-top-left-small\\!": {
    "border-top-left-radius": "0.125rem !important"
  },
  ".rounded-top-right-small": {
    "border-top-right-radius": "0.125rem"
  },
  ".rounded-top-right-small\\!": {
    "border-top-right-radius": "0.125rem !important"
  },
  ".rounded-bottom-left-6": {
    "border-bottom-left-radius": "1.5rem"
  },
  ".rounded-bottom-left-6\\!": {
    "border-bottom-left-radius": "1.5rem !important"
  },
  ".rounded-bottom-right-6": {
    "border-bottom-right-radius": "1.5rem"
  },
  ".rounded-bottom-right-6\\!": {
    "border-bottom-right-radius": "1.5rem !important"
  },
  ".rounded-top-left-6": {
    "border-top-left-radius": "1.5rem"
  },
  ".rounded-top-left-6\\!": {
    "border-top-left-radius": "1.5rem !important"
  },
  ".rounded-top-right-6": {
    "border-top-right-radius": "1.5rem"
  },
  ".rounded-top-right-6\\!": {
    "border-top-right-radius": "1.5rem !important"
  },
  ".inset-border-1-gray-100": {
    "box-shadow": "inset 0 0 0 1px var(--gray-100, #dcdcde)"
  },
  ".inset-border-1-gray-100\\!": {
    "box-shadow": "inset 0 0 0 1px var(--gray-100, #dcdcde) !important"
  },
  ".inset-border-1-gray-200": {
    "box-shadow": "inset 0 0 0 1px var(--gray-200, #bfbfc3)"
  },
  ".inset-border-1-gray-200\\!": {
    "box-shadow": "inset 0 0 0 1px var(--gray-200, #bfbfc3) !important"
  },
  ".inset-border-1-gray-400": {
    "box-shadow": "inset 0 0 0 1px var(--gray-400, #89888d)"
  },
  ".inset-border-1-gray-400\\!": {
    "box-shadow": "inset 0 0 0 1px var(--gray-400, #89888d) !important"
  },
  ".inset-border-1-gray-600": {
    "box-shadow": "inset 0 0 0 1px var(--gray-600, #626168)"
  },
  ".inset-border-1-gray-600\\!": {
    "box-shadow": "inset 0 0 0 1px var(--gray-600, #626168) !important"
  },
  ".inset-border-2-gray-300": {
    "box-shadow": "inset 0 0 0 2px var(--gray-300, #a4a3a8)"
  },
  ".inset-border-2-gray-300\\!": {
    "box-shadow": "inset 0 0 0 2px var(--gray-300, #a4a3a8) !important"
  },
  ".inset-border-2-gray-400": {
    "box-shadow": "inset 0 0 0 2px var(--gray-400, #89888d)"
  },
  ".inset-border-2-gray-400\\!": {
    "box-shadow": "inset 0 0 0 2px var(--gray-400, #89888d) !important"
  },
  ".inset-border-y-1-gray-200": {
    "box-shadow": "inset 0 1px 0 0 var(--gray-200, #bfbfc3), inset 0 -1px 0 0 var(--gray-200, #bfbfc3)"
  },
  ".inset-border-y-1-gray-200\\!": {
    "box-shadow": "inset 0 1px 0 0 var(--gray-200, #bfbfc3), inset 0 -1px 0 0 var(--gray-200, #bfbfc3) !important"
  },
  ".inset-border-y-1-gray-100": {
    "box-shadow": "inset 0 1px 0 0 var(--gray-100, #dcdcde), inset 0 -1px 0 0 var(--gray-100, #dcdcde)"
  },
  ".inset-border-y-1-gray-100\\!": {
    "box-shadow": "inset 0 1px 0 0 var(--gray-100, #dcdcde), inset 0 -1px 0 0 var(--gray-100, #dcdcde) !important"
  },
  ".inset-border-b-1-gray-100": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-100, #dcdcde)"
  },
  ".inset-border-b-1-gray-100\\!": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-100, #dcdcde) !important"
  },
  ".inset-border-b-2-gray-100": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-100, #dcdcde)"
  },
  ".inset-border-b-2-gray-100\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-100, #dcdcde) !important"
  },
  ".inset-border-l-4-gray-100": {
    "box-shadow": "inset 4px 0 0 0 var(--gray-100, #dcdcde)"
  },
  ".inset-border-l-4-gray-100\\!": {
    "box-shadow": "inset 4px 0 0 0 var(--gray-100, #dcdcde) !important"
  },
  ".inset-border-b-1-gray-200": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-200, #bfbfc3)"
  },
  ".inset-border-b-1-gray-200\\!": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-200, #bfbfc3) !important"
  },
  ".inset-border-b-2-gray-200": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-200, #bfbfc3)"
  },
  ".inset-border-b-2-gray-200\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-200, #bfbfc3) !important"
  },
  ".inset-border-b-1-gray-300": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-300, #a4a3a8)"
  },
  ".inset-border-b-1-gray-300\\!": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-300, #a4a3a8) !important"
  },
  ".inset-border-b-2-gray-300": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-300, #a4a3a8)"
  },
  ".inset-border-b-2-gray-300\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-300, #a4a3a8) !important"
  },
  ".inset-border-b-2-gray-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-500, #737278)"
  },
  ".inset-border-b-2-gray-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--gray-500, #737278) !important"
  },
  ".inset-border-b-1-gray-900": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-900, #333238)"
  },
  ".inset-border-b-1-gray-900\\!": {
    "box-shadow": "inset 0 -1px 0 0 var(--gray-900, #333238) !important"
  },
  ".inset-border-1-blue-500": {
    "box-shadow": "inset 0 0 0 1px var(--blue-500, #1f75cb)"
  },
  ".inset-border-1-blue-500\\!": {
    "box-shadow": "inset 0 0 0 1px var(--blue-500, #1f75cb) !important"
  },
  ".inset-border-1-blue-600": {
    "box-shadow": "inset 0 0 0 1px var(--blue-600, #1068bf)"
  },
  ".inset-border-1-blue-600\\!": {
    "box-shadow": "inset 0 0 0 1px var(--blue-600, #1068bf) !important"
  },
  ".inset-border-b-2-blue-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--blue-500, #1f75cb)"
  },
  ".inset-border-b-2-blue-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--blue-500, #1f75cb) !important"
  },
  ".inset-border-1-green-500": {
    "box-shadow": "inset 0 0 0 1px var(--green-500, #108548)"
  },
  ".inset-border-1-green-500\\!": {
    "box-shadow": "inset 0 0 0 1px var(--green-500, #108548) !important"
  },
  ".inset-border-1-green-600": {
    "box-shadow": "inset 0 0 0 1px var(--green-600, #217645)"
  },
  ".inset-border-1-green-600\\!": {
    "box-shadow": "inset 0 0 0 1px var(--green-600, #217645) !important"
  },
  ".inset-border-2-blue-400": {
    "box-shadow": "inset 0 0 0 2px var(--blue-400, #428fdc)"
  },
  ".focus-inset-border-2-blue-400": {
    "&:focus": {
      "box-shadow": "inset 0 0 0 2px var(--blue-400, #428fdc)"
    }
  },
  ".inset-border-2-blue-400\\!": {
    "box-shadow": "inset 0 0 0 2px var(--blue-400, #428fdc) !important"
  },
  ".focus-inset-border-2-blue-400\\!": {
    "&:focus": {
      "box-shadow": "inset 0 0 0 2px var(--blue-400, #428fdc) !important"
    }
  },
  ".inset-border-2-green-400": {
    "box-shadow": "inset 0 0 0 2px var(--green-400, #2da160)"
  },
  ".inset-border-2-green-400\\!": {
    "box-shadow": "inset 0 0 0 2px var(--green-400, #2da160) !important"
  },
  ".inset-border-1-orange-500": {
    "box-shadow": "inset 0 0 0 1px var(--orange-500, #ab6100)"
  },
  ".inset-border-1-orange-500\\!": {
    "box-shadow": "inset 0 0 0 1px var(--orange-500, #ab6100) !important"
  },
  ".inset-border-1-orange-600": {
    "box-shadow": "inset 0 0 0 1px var(--orange-600, #9e5400)"
  },
  ".inset-border-1-orange-600\\!": {
    "box-shadow": "inset 0 0 0 1px var(--orange-600, #9e5400) !important"
  },
  ".inset-border-1-red-300": {
    "box-shadow": "inset 0 0 0 1px var(--red-300, #f57f6c)"
  },
  ".inset-border-1-red-300\\!": {
    "box-shadow": "inset 0 0 0 1px var(--red-300, #f57f6c) !important"
  },
  ".inset-border-1-red-400": {
    "box-shadow": "inset 0 0 0 1px var(--red-400, #ec5941)"
  },
  ".inset-border-1-red-400\\!": {
    "box-shadow": "inset 0 0 0 1px var(--red-400, #ec5941) !important"
  },
  ".inset-border-1-red-500": {
    "box-shadow": "inset 0 0 0 1px var(--red-500, #dd2b0e)"
  },
  ".inset-border-1-red-500\\!": {
    "box-shadow": "inset 0 0 0 1px var(--red-500, #dd2b0e) !important"
  },
  ".inset-border-1-red-600": {
    "box-shadow": "inset 0 0 0 1px var(--red-600, #c91c00)"
  },
  ".inset-border-1-red-600\\!": {
    "box-shadow": "inset 0 0 0 1px var(--red-600, #c91c00) !important"
  },
  ".inset-border-l-3-red-600": {
    "box-shadow": "inset 3px 0 0 0 var(--red-600, #c91c00)"
  },
  ".inset-border-l-3-red-600\\!": {
    "box-shadow": "inset 3px 0 0 0 var(--red-600, #c91c00) !important"
  },
  ".inset-border-1-gray-a-08": {
    "box-shadow": "inset 0 0 0 1px var(--t-gray-a-08, #1f1e2414)"
  },
  ".inset-border-1-gray-a-08\\!": {
    "box-shadow": "inset 0 0 0 1px var(--t-gray-a-08, #1f1e2414) !important"
  },
  ".inset-border-b-2-theme-accent": {
    "box-shadow": "inset 0 -2px 0 0 var(--gl-theme-accent, var(--theme-indigo-500, #6666c4))"
  },
  ".inset-border-b-2-theme-accent\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--gl-theme-accent, var(--theme-indigo-500, #6666c4)) !important"
  },
  ".inset-border-b-2-theme-indigo-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-indigo-500, #6666c4)"
  },
  ".inset-border-b-2-theme-indigo-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-indigo-500, #6666c4) !important"
  },
  ".inset-border-b-2-theme-indigo-300": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-indigo-300, #a2a2e6)"
  },
  ".inset-border-b-2-theme-indigo-300\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-indigo-300, #a2a2e6) !important"
  },
  ".inset-border-b-2-theme-red-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-red-500, #ad4a3b)"
  },
  ".inset-border-b-2-theme-red-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-red-500, #ad4a3b) !important"
  },
  ".inset-border-b-2-theme-light-red-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-light-red-500, #c24b38)"
  },
  ".inset-border-b-2-theme-light-red-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-light-red-500, #c24b38) !important"
  },
  ".inset-border-b-2-theme-blue-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-blue-500, #4977a5)"
  },
  ".inset-border-b-2-theme-blue-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-blue-500, #4977a5) !important"
  },
  ".inset-border-b-2-theme-light-blue-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-light-blue-500, #3476b9)"
  },
  ".inset-border-b-2-theme-light-blue-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-light-blue-500, #3476b9) !important"
  },
  ".inset-border-b-2-theme-green-300": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-green-300, #69af7d)"
  },
  ".inset-border-b-2-theme-green-300\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-green-300, #69af7d) !important"
  },
  ".inset-border-b-2-theme-green-500": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-green-500, #308258)"
  },
  ".inset-border-b-2-theme-green-500\\!": {
    "box-shadow": "inset 0 -2px 0 0 var(--theme-green-500, #308258) !important"
  },
  ".shadow-none\\!": {
    "box-shadow": "none !important"
  },
  ".shadow\\!": {
    "box-shadow": "0 1px 4px 0 #0000004d !important"
  },
  ".shadow-x0-y2-b4-s0": {
    "box-shadow": "0 2px 4px 0 #0000001a"
  },
  ".shadow-x0-y2-b4-s0\\!": {
    "box-shadow": "0 2px 4px 0 #0000001a !important"
  },
  ".shadow-blue-200-x0-y0-b4-s2": {
    "box-shadow": "0 0 4px 2px var(--blue-200, #9dc7f1)"
  },
  ".shadow-blue-200-x0-y0-b4-s2\\!": {
    "box-shadow": "0 0 4px 2px var(--blue-200, #9dc7f1) !important"
  },
  ".shadow-x0-y0-b3-s1-blue-500": {
    "box-shadow": "inset 0 0 3px 1px var(--blue-500, #1f75cb)"
  },
  ".shadow-x0-y0-b3-s1-blue-500\\!": {
    "box-shadow": "inset 0 0 3px 1px var(--blue-500, #1f75cb) !important"
  },
  ".shadow-sm\\!": {
    "box-shadow": "0 1px 2px var(--t-gray-a-08, #1f1e2414) !important"
  },
  ".shadow-md\\!": {
    "box-shadow": "0 2px 8px var(--t-gray-a-16, #1f1e2429), 0 0 2px var(--t-gray-a-16, #1f1e2429) !important"
  },
  ".shadow-lg\\!": {
    "box-shadow": "0 4px 12px var(--t-gray-a-16, #1f1e2429), 0 0 4px var(--t-gray-a-16, #1f1e2429) !important"
  },
  ".clearfix": {
    "&::after": {
      "display": "block",
      "clear": "both",
      "content": "\"\""
    }
  },
  ".clearfix\\!": {
    "&::after": {
      "display": "block !important",
      "clear": "both !important",
      "content": "\"\" !important"
    }
  },
  ".reset-color": {
    "color": "inherit"
  },
  ".reset-color\\!": {
    "color": "inherit !important"
  },
  ".text-transparent": {
    "color": "transparent"
  },
  ".text-transparent\\!": {
    "color": "transparent !important"
  },
  ".hover-text-white": {
    "&:hover": {
      "color": "var(--white, #fff)"
    }
  },
  ".text-white\\!": {
    "color": "var(--white, #fff) !important"
  },
  ".hover-text-white\\!": {
    "&:hover": {
      "color": "var(--white, #fff) !important"
    }
  },
  ".text-contrast-light": {
    "color": "#fff"
  },
  ".text-contrast-light\\!": {
    "color": "#fff !important"
  },
  ".text-body": {
    "color": "var(--gl-text-color, #333238)"
  },
  ".text-body\\!": {
    "color": "var(--gl-text-color, #333238) !important"
  },
  ".text-secondary": {
    "color": "var(--gl-text-secondary, #737278)"
  },
  ".text-secondary\\!": {
    "color": "var(--gl-text-secondary, #737278) !important"
  },
  ".sm-text-body": {
    "@media (min-width: 576px)": {
      "color": "var(--gl-text-color, #333238)"
    }
  },
  ".sm-text-body\\!": {
    "@media (min-width: 576px)": {
      "color": "var(--gl-text-color, #333238) !important"
    }
  },
  ".text-black-normal": {
    "color": "var(--gray-900, #333)"
  },
  ".text-black-normal\\!": {
    "color": "var(--gray-900, #333) !important"
  },
  ".text-gray-100\\!": {
    "color": "var(--gray-100, #dcdcde) !important"
  },
  ".text-gray-200\\!": {
    "color": "var(--gray-200, #bfbfc3) !important"
  },
  ".text-gray-300\\!": {
    "color": "var(--gray-300, #a4a3a8) !important"
  },
  ".text-gray-400\\!": {
    "color": "var(--gray-400, #89888d) !important"
  },
  ".text-gray-500\\!": {
    "color": "var(--gray-500, #737278) !important"
  },
  ".text-gray-600\\!": {
    "color": "var(--gray-600, #626168) !important"
  },
  ".text-gray-700\\!": {
    "color": "var(--gray-700, #535158) !important"
  },
  ".text-gray-800\\!": {
    "color": "var(--gray-800, #434248) !important"
  },
  ".active-text-gray-900": {
    "&:active": {
      "color": "var(--gray-900, #333238)"
    }
  },
  ".focus-text-gray-900": {
    "&:focus": {
      "color": "var(--gray-900, #333238)"
    }
  },
  ".hover-text-gray-900": {
    "&:hover": {
      "color": "var(--gray-900, #333238)"
    }
  },
  ".text-gray-900\\!": {
    "color": "var(--gray-900, #333238) !important"
  },
  ".active-text-gray-900\\!": {
    "&:active": {
      "color": "var(--gray-900, #333238) !important"
    }
  },
  ".focus-text-gray-900\\!": {
    "&:focus": {
      "color": "var(--gray-900, #333238) !important"
    }
  },
  ".hover-text-gray-900\\!": {
    "&:hover": {
      "color": "var(--gray-900, #333238) !important"
    }
  },
  ".text-gray-950\\!": {
    "color": "var(--gray-950, #1f1e24) !important"
  },
  ".text-blue-200\\!": {
    "color": "var(--blue-200, #9dc7f1) !important"
  },
  ".text-blue-300\\!": {
    "color": "var(--blue-300, #63a6e9) !important"
  },
  ".text-blue-400\\!": {
    "color": "var(--blue-400, #428fdc) !important"
  },
  ".text-blue-500\\!": {
    "color": "var(--blue-500, #1f75cb) !important"
  },
  ".hover-text-blue-600": {
    "&:hover": {
      "color": "var(--blue-600, #1068bf)"
    }
  },
  ".text-blue-600\\!": {
    "color": "var(--blue-600, #1068bf) !important"
  },
  ".hover-text-blue-600\\!": {
    "&:hover": {
      "color": "var(--blue-600, #1068bf) !important"
    }
  },
  ".text-blue-700\\!": {
    "color": "var(--blue-700, #0b5cad) !important"
  },
  ".hover-text-blue-800": {
    "&:hover": {
      "color": "var(--blue-800, #064787)"
    }
  },
  ".text-blue-800\\!": {
    "color": "var(--blue-800, #064787) !important"
  },
  ".hover-text-blue-800\\!": {
    "&:hover": {
      "color": "var(--blue-800, #064787) !important"
    }
  },
  ".text-blue-900\\!": {
    "color": "var(--blue-900, #033464) !important"
  },
  ".text-green-400\\!": {
    "color": "var(--green-400, #2da160) !important"
  },
  ".text-green-500\\!": {
    "color": "var(--green-500, #108548) !important"
  },
  ".text-green-600\\!": {
    "color": "var(--green-600, #217645) !important"
  },
  ".text-green-700\\!": {
    "color": "var(--green-700, #24663b) !important"
  },
  ".text-green-800\\!": {
    "color": "var(--green-800, #0d532a) !important"
  },
  ".text-green-900\\!": {
    "color": "var(--green-900, #0a4020) !important"
  },
  ".text-theme-green-800\\!": {
    "color": "var(--theme-green-800, #155635) !important"
  },
  ".text-orange-300\\!": {
    "color": "var(--orange-300, #d99530) !important"
  },
  ".text-orange-400\\!": {
    "color": "var(--orange-400, #c17d10) !important"
  },
  ".text-orange-500\\!": {
    "color": "var(--orange-500, #ab6100) !important"
  },
  ".text-orange-600\\!": {
    "color": "var(--orange-600, #9e5400) !important"
  },
  ".text-orange-700\\!": {
    "color": "var(--orange-700, #8f4700) !important"
  },
  ".text-orange-800\\!": {
    "color": "var(--orange-800, #703800) !important"
  },
  ".text-orange-900\\!": {
    "color": "var(--orange-900, #5c2900) !important"
  },
  ".text-red-300\\!": {
    "color": "var(--red-300, #f57f6c) !important"
  },
  ".text-red-500\\!": {
    "color": "var(--red-500, #dd2b0e) !important"
  },
  ".text-red-600\\!": {
    "color": "var(--red-600, #c91c00) !important"
  },
  ".text-red-700\\!": {
    "color": "var(--red-700, #ae1800) !important"
  },
  ".text-red-800\\!": {
    "color": "var(--red-800, #8d1300) !important"
  },
  ".text-red-900\\!": {
    "color": "var(--red-900, #660e00) !important"
  },
  ".text-purple-500\\!": {
    "color": "var(--purple-500, #7b58cf) !important"
  },
  ".text-purple-600\\!": {
    "color": "var(--purple-600, #694cc0) !important"
  },
  ".text-purple-700\\!": {
    "color": "var(--purple-700, #5943b6) !important"
  },
  ".text-purple-800\\!": {
    "color": "var(--purple-800, #453894) !important"
  },
  ".text-theme-indigo-200\\!": {
    "color": "var(--theme-indigo-200, #c7c7f2) !important"
  },
  ".text-theme-indigo-300\\!": {
    "color": "var(--theme-indigo-300, #a2a2e6) !important"
  },
  ".text-theme-indigo-900\\!": {
    "color": "var(--theme-indigo-900, #222261) !important"
  },
  ".dark .gl-dark-invert-keep-hue": {
    "filter": "invert(0.8) hue-rotate(180deg)"
  },
  ".dark .gl-dark-invert-keep-hue\\!": {
    "filter": "invert(0.8) hue-rotate(180deg) !important"
  },
  ".-flex-center": {
    "display": "flex",
    "align-items": "center",
    "justify-content": "center"
  },
  ".-flex-center\\!": {
    "display": "flex !important",
    "align-items": "center !important",
    "justify-content": "center !important"
  },
  ".cursor-default\\!": {
    "cursor": "default !important"
  },
  ".hover-cursor-pointer": {
    "&:hover": {
      "cursor": "pointer"
    }
  },
  ".cursor-pointer\\!": {
    "cursor": "pointer !important"
  },
  ".hover-cursor-pointer\\!": {
    "&:hover": {
      "cursor": "pointer !important"
    }
  },
  ".cursor-grab\\!": {
    "cursor": "grab !important"
  },
  ".cursor-grabbing\\!": {
    "cursor": "grabbing !important"
  },
  ".hover-cursor-not-allowed": {
    "&:hover": {
      "cursor": "not-allowed"
    }
  },
  ".cursor-not-allowed\\!": {
    "cursor": "not-allowed !important"
  },
  ".hover-cursor-not-allowed\\!": {
    "&:hover": {
      "cursor": "not-allowed !important"
    }
  },
  ".cursor-text\\!": {
    "cursor": "text !important"
  },
  ".hover-cursor-crosshair": {
    "&:hover": {
      "cursor": "crosshair"
    }
  },
  ".cursor-crosshair\\!": {
    "cursor": "crosshair !important"
  },
  ".hover-cursor-crosshair\\!": {
    "&:hover": {
      "cursor": "crosshair !important"
    }
  },
  ".cursor-help\\!": {
    "cursor": "help !important"
  },
  ".deprecated-top-66vh": {
    "top": "66vh"
  },
  ".deprecated-top-66vh\\!": {
    "top": "66vh !important"
  },
  ".number-as-text-input": {
    "-moz-appearance": "textfield",
    "&::-webkit-outer-spin-button": {
      "-webkit-appearance": "none",
      "margin": "0"
    },
    "&::-webkit-inner-spin-button": {
      "-webkit-appearance": "none",
      "margin": "0"
    }
  },
  ".number-as-text-input\\!": {
    "-moz-appearance": "textfield !important",
    "&::-webkit-outer-spin-button": {
      "-webkit-appearance": "none !important",
      "margin": "0 !important"
    },
    "&::-webkit-inner-spin-button": {
      "-webkit-appearance": "none !important",
      "margin": "0 !important"
    }
  },
  ".display-none": {
    "display": "none"
  },
  ".display-none\\!": {
    "display": "none !important"
  },
  ".sm-display-none": {
    "@media (min-width: 576px)": {
      "display": "none"
    }
  },
  ".sm-display-none\\!": {
    "@media (min-width: 576px)": {
      "display": "none !important"
    }
  },
  ".md-display-none": {
    "@media (min-width: 768px)": {
      "display": "none"
    }
  },
  ".md-display-none\\!": {
    "@media (min-width: 768px)": {
      "display": "none !important"
    }
  },
  ".lg-display-none": {
    "@media (min-width: 992px)": {
      "display": "none"
    }
  },
  ".lg-display-none\\!": {
    "@media (min-width: 992px)": {
      "display": "none !important"
    }
  },
  ".display-flex": {
    "display": "flex"
  },
  ".display-flex\\!": {
    "display": "flex !important"
  },
  ".sm-display-flex": {
    "@media (min-width: 576px)": {
      "display": "flex"
    }
  },
  ".sm-display-flex\\!": {
    "@media (min-width: 576px)": {
      "display": "flex !important"
    }
  },
  ".md-display-flex": {
    "@media (min-width: 768px)": {
      "display": "flex"
    }
  },
  ".md-display-flex\\!": {
    "@media (min-width: 768px)": {
      "display": "flex !important"
    }
  },
  ".lg-display-flex": {
    "@media (min-width: 992px)": {
      "display": "flex"
    }
  },
  ".lg-display-flex\\!": {
    "@media (min-width: 992px)": {
      "display": "flex !important"
    }
  },
  ".display-inline-flex": {
    "display": "inline-flex"
  },
  ".display-inline-flex\\!": {
    "display": "inline-flex !important"
  },
  ".sm-display-inline-flex": {
    "@media (min-width: 576px)": {
      "display": "inline-flex"
    }
  },
  ".sm-display-inline-flex\\!": {
    "@media (min-width: 576px)": {
      "display": "inline-flex !important"
    }
  },
  ".md-display-inline-flex": {
    "@media (min-width: 768px)": {
      "display": "inline-flex"
    }
  },
  ".md-display-inline-flex\\!": {
    "@media (min-width: 768px)": {
      "display": "inline-flex !important"
    }
  },
  ".lg-display-inline-flex": {
    "@media (min-width: 992px)": {
      "display": "inline-flex"
    }
  },
  ".lg-display-inline-flex\\!": {
    "@media (min-width: 992px)": {
      "display": "inline-flex !important"
    }
  },
  ".display-block": {
    "display": "block"
  },
  ".display-block\\!": {
    "display": "block !important"
  },
  ".sm-display-block": {
    "@media (min-width: 576px)": {
      "display": "block"
    }
  },
  ".sm-display-block\\!": {
    "@media (min-width: 576px)": {
      "display": "block !important"
    }
  },
  ".md-display-block": {
    "@media (min-width: 768px)": {
      "display": "block"
    }
  },
  ".md-display-block\\!": {
    "@media (min-width: 768px)": {
      "display": "block !important"
    }
  },
  ".lg-display-block": {
    "@media (min-width: 992px)": {
      "display": "block"
    }
  },
  ".lg-display-block\\!": {
    "@media (min-width: 992px)": {
      "display": "block !important"
    }
  },
  ".display-inline": {
    "display": "inline"
  },
  ".display-inline\\!": {
    "display": "inline !important"
  },
  ".sm-display-inline": {
    "@media (min-width: 576px)": {
      "display": "inline"
    }
  },
  ".sm-display-inline\\!": {
    "@media (min-width: 576px)": {
      "display": "inline !important"
    }
  },
  ".md-display-inline": {
    "@media (min-width: 768px)": {
      "display": "inline"
    }
  },
  ".md-display-inline\\!": {
    "@media (min-width: 768px)": {
      "display": "inline !important"
    }
  },
  ".lg-display-inline": {
    "@media (min-width: 992px)": {
      "display": "inline"
    }
  },
  ".lg-display-inline\\!": {
    "@media (min-width: 992px)": {
      "display": "inline !important"
    }
  },
  ".display-inline-block": {
    "display": "inline-block"
  },
  ".display-inline-block\\!": {
    "display": "inline-block !important"
  },
  ".sm-display-inline-block": {
    "@media (min-width: 576px)": {
      "display": "inline-block"
    }
  },
  ".sm-display-inline-block\\!": {
    "@media (min-width: 576px)": {
      "display": "inline-block !important"
    }
  },
  ".md-display-inline-block": {
    "@media (min-width: 768px)": {
      "display": "inline-block"
    }
  },
  ".md-display-inline-block\\!": {
    "@media (min-width: 768px)": {
      "display": "inline-block !important"
    }
  },
  ".lg-display-inline-block": {
    "@media (min-width: 992px)": {
      "display": "inline-block"
    }
  },
  ".lg-display-inline-block\\!": {
    "@media (min-width: 992px)": {
      "display": "inline-block !important"
    }
  },
  ".display-table": {
    "display": "table"
  },
  ".display-table\\!": {
    "display": "table !important"
  },
  ".display-table-row": {
    "display": "table-row"
  },
  ".display-table-row\\!": {
    "display": "table-row !important"
  },
  ".display-table-cell": {
    "display": "table-cell"
  },
  ".display-table-cell\\!": {
    "display": "table-cell !important"
  },
  ".display-grid": {
    "display": "grid"
  },
  ".display-grid\\!": {
    "display": "grid !important"
  },
  ".sm-display-grid": {
    "@media (min-width: 576px)": {
      "display": "grid"
    }
  },
  ".sm-display-grid\\!": {
    "@media (min-width: 576px)": {
      "display": "grid !important"
    }
  },
  ".md-display-grid": {
    "@media (min-width: 768px)": {
      "display": "grid"
    }
  },
  ".md-display-grid\\!": {
    "@media (min-width: 768px)": {
      "display": "grid !important"
    }
  },
  ".sm-display-table-cell": {
    "@media (min-width: 576px)": {
      "display": "table-cell"
    }
  },
  ".sm-display-table-cell\\!": {
    "@media (min-width: 576px)": {
      "display": "table-cell !important"
    }
  },
  ".md-display-table-cell": {
    "@media (min-width: 768px)": {
      "display": "table-cell"
    }
  },
  ".md-display-table-cell\\!": {
    "@media (min-width: 768px)": {
      "display": "table-cell !important"
    }
  },
  ".lg-display-table-cell": {
    "@media (min-width: 992px)": {
      "display": "table-cell"
    }
  },
  ".lg-display-table-cell\\!": {
    "@media (min-width: 992px)": {
      "display": "table-cell !important"
    }
  },
  ".display-contents": {
    "display": "contents"
  },
  ".display-contents\\!": {
    "display": "contents !important"
  },
  ".align-items-baseline": {
    "align-items": "baseline"
  },
  ".align-items-baseline\\!": {
    "align-items": "baseline !important"
  },
  ".align-items-center": {
    "align-items": "center"
  },
  ".align-items-center\\!": {
    "align-items": "center !important"
  },
  ".align-items-flex-start": {
    "align-items": "flex-start"
  },
  ".align-items-flex-start\\!": {
    "align-items": "flex-start !important"
  },
  ".align-items-flex-end": {
    "align-items": "flex-end"
  },
  ".align-items-flex-end\\!": {
    "align-items": "flex-end !important"
  },
  ".align-items-stretch": {
    "align-items": "stretch"
  },
  ".align-items-stretch\\!": {
    "align-items": "stretch !important"
  },
  ".lg-align-items-baseline": {
    "@media (min-width: 992px)": {
      "align-items": "baseline"
    }
  },
  ".lg-align-items-baseline\\!": {
    "@media (min-width: 992px)": {
      "align-items": "baseline !important"
    }
  },
  ".sm-align-items-center": {
    "@media (min-width: 576px)": {
      "align-items": "center"
    }
  },
  ".sm-align-items-center\\!": {
    "@media (min-width: 576px)": {
      "align-items": "center !important"
    }
  },
  ".md-align-items-center": {
    "@media (min-width: 768px)": {
      "align-items": "center"
    }
  },
  ".md-align-items-center\\!": {
    "@media (min-width: 768px)": {
      "align-items": "center !important"
    }
  },
  ".lg-align-items-center": {
    "@media (min-width: 992px)": {
      "align-items": "center"
    }
  },
  ".lg-align-items-center\\!": {
    "@media (min-width: 992px)": {
      "align-items": "center !important"
    }
  },
  ".sm-align-items-flex-start": {
    "@media (min-width: 576px)": {
      "align-items": "flex-start"
    }
  },
  ".sm-align-items-flex-start\\!": {
    "@media (min-width: 576px)": {
      "align-items": "flex-start !important"
    }
  },
  ".sm-align-items-flex-end": {
    "@media (min-width: 576px)": {
      "align-items": "flex-end"
    }
  },
  ".sm-align-items-flex-end\\!": {
    "@media (min-width: 576px)": {
      "align-items": "flex-end !important"
    }
  },
  ".md-align-items-flex-start": {
    "@media (min-width: 768px)": {
      "align-items": "flex-start"
    }
  },
  ".md-align-items-flex-start\\!": {
    "@media (min-width: 768px)": {
      "align-items": "flex-start !important"
    }
  },
  ".lg-align-items-flex-start": {
    "@media (min-width: 992px)": {
      "align-items": "flex-start"
    }
  },
  ".lg-align-items-flex-start\\!": {
    "@media (min-width: 992px)": {
      "align-items": "flex-start !important"
    }
  },
  ".lg-align-items-flex-end": {
    "@media (min-width: 992px)": {
      "align-items": "flex-end"
    }
  },
  ".lg-align-items-flex-end\\!": {
    "@media (min-width: 992px)": {
      "align-items": "flex-end !important"
    }
  },
  ".flex-wrap\\!": {
    "flex-wrap": "wrap !important"
  },
  ".lg-flex-wrap": {
    "@media (min-width: 992px)": {
      "flex-wrap": "wrap"
    }
  },
  ".lg-flex-wrap\\!": {
    "@media (min-width: 992px)": {
      "flex-wrap": "wrap !important"
    }
  },
  ".xl-flex-wrap": {
    "@media (min-width: 1200px)": {
      "flex-wrap": "wrap"
    }
  },
  ".xl-flex-wrap\\!": {
    "@media (min-width: 1200px)": {
      "flex-wrap": "wrap !important"
    }
  },
  ".sm-flex-wrap": {
    "@media (min-width: 576px)": {
      "flex-wrap": "wrap"
    }
  },
  ".sm-flex-wrap\\!": {
    "@media (min-width: 576px)": {
      "flex-wrap": "wrap !important"
    }
  },
  ".flex-wrap-reverse\\!": {
    "flex-wrap": "wrap-reverse !important"
  },
  ".flex-nowrap\\!": {
    "flex-wrap": "nowrap !important"
  },
  ".md-flex-nowrap": {
    "@media (min-width: 768px)": {
      "flex-wrap": "nowrap"
    }
  },
  ".md-flex-nowrap\\!": {
    "@media (min-width: 768px)": {
      "flex-wrap": "nowrap !important"
    }
  },
  ".sm-flex-nowrap": {
    "@media (min-width: 576px)": {
      "flex-wrap": "nowrap"
    }
  },
  ".sm-flex-nowrap\\!": {
    "@media (min-width: 576px)": {
      "flex-wrap": "nowrap !important"
    }
  },
  ".flex-direction-column": {
    "flex-direction": "column"
  },
  ".flex-direction-column\\!": {
    "flex-direction": "column !important"
  },
  ".md-flex-direction-column": {
    "@media (min-width: 768px)": {
      "flex-direction": "column"
    }
  },
  ".md-flex-direction-column\\!": {
    "@media (min-width: 768px)": {
      "flex-direction": "column !important"
    }
  },
  ".lg-flex-direction-column": {
    "@media (min-width: 992px)": {
      "flex-direction": "column"
    }
  },
  ".lg-flex-direction-column\\!": {
    "@media (min-width: 992px)": {
      "flex-direction": "column !important"
    }
  },
  ".flex-direction-column-reverse": {
    "flex-direction": "column-reverse"
  },
  ".flex-direction-column-reverse\\!": {
    "flex-direction": "column-reverse !important"
  },
  ".flex-direction-row": {
    "flex-direction": "row"
  },
  ".flex-direction-row\\!": {
    "flex-direction": "row !important"
  },
  ".sm-flex-direction-row": {
    "@media (min-width: 576px)": {
      "flex-direction": "row"
    }
  },
  ".sm-flex-direction-row\\!": {
    "@media (min-width: 576px)": {
      "flex-direction": "row !important"
    }
  },
  ".md-flex-direction-row": {
    "@media (min-width: 768px)": {
      "flex-direction": "row"
    }
  },
  ".md-flex-direction-row\\!": {
    "@media (min-width: 768px)": {
      "flex-direction": "row !important"
    }
  },
  ".lg-flex-direction-row": {
    "@media (min-width: 992px)": {
      "flex-direction": "row"
    }
  },
  ".lg-flex-direction-row\\!": {
    "@media (min-width: 992px)": {
      "flex-direction": "row !important"
    }
  },
  ".xl-flex-direction-row": {
    "@media (min-width: 1200px)": {
      "flex-direction": "row"
    }
  },
  ".xl-flex-direction-row\\!": {
    "@media (min-width: 1200px)": {
      "flex-direction": "row !important"
    }
  },
  ".flex-direction-row-reverse": {
    "flex-direction": "row-reverse"
  },
  ".flex-direction-row-reverse\\!": {
    "flex-direction": "row-reverse !important"
  },
  ".sm-flex-direction-row-reverse": {
    "@media (min-width: 576px)": {
      "flex-direction": "row-reverse"
    }
  },
  ".sm-flex-direction-row-reverse\\!": {
    "@media (min-width: 576px)": {
      "flex-direction": "row-reverse !important"
    }
  },
  ".md-flex-direction-row-reverse": {
    "@media (min-width: 768px)": {
      "flex-direction": "row-reverse"
    }
  },
  ".md-flex-direction-row-reverse\\!": {
    "@media (min-width: 768px)": {
      "flex-direction": "row-reverse !important"
    }
  },
  ".flex-shrink-0\\!": {
    "flex-shrink": "0 !important"
  },
  ".flex-grow-0\\!": {
    "flex-grow": "0 !important"
  },
  ".flex-grow-1": {
    "flex-grow": "1"
  },
  ".flex-grow-1\\!": {
    "flex-grow": "1 !important"
  },
  ".flex-grow-2": {
    "flex-grow": "2"
  },
  ".flex-grow-2\\!": {
    "flex-grow": "2 !important"
  },
  ".md-flex-grow-0": {
    "@media (min-width: 768px)": {
      "flex-grow": "0"
    }
  },
  ".md-flex-grow-0\\!": {
    "@media (min-width: 768px)": {
      "flex-grow": "0 !important"
    }
  },
  ".md-flex-grow-1": {
    "@media (min-width: 992px)": {
      "flex-grow": "1"
    }
  },
  ".md-flex-grow-1\\!": {
    "@media (min-width: 992px)": {
      "flex-grow": "1 !important"
    }
  },
  ".lg-flex-grow-1": {
    "@media (min-width: 992px)": {
      "flex-grow": "1"
    }
  },
  ".lg-flex-grow-1\\!": {
    "@media (min-width: 992px)": {
      "flex-grow": "1 !important"
    }
  },
  ".flex-basis-0": {
    "flex-basis": "0"
  },
  ".flex-basis-0\\!": {
    "flex-basis": "0 !important"
  },
  ".flex-basis-quarter": {
    "flex-basis": "25%"
  },
  ".flex-basis-quarter\\!": {
    "flex-basis": "25% !important"
  },
  ".flex-basis-third": {
    "flex-basis": "33%"
  },
  ".flex-basis-third\\!": {
    "flex-basis": "33% !important"
  },
  ".md-flex-basis-13": {
    "@media (min-width: 768px)": {
      "flex-basis": "6rem"
    }
  },
  ".md-flex-basis-13\\!": {
    "@media (min-width: 768px)": {
      "flex-basis": "6rem !important"
    }
  },
  ".md-flex-basis-third": {
    "@media (min-width: 768px)": {
      "flex-basis": "33%"
    }
  },
  ".md-flex-basis-third\\!": {
    "@media (min-width: 768px)": {
      "flex-basis": "33% !important"
    }
  },
  ".flex-basis-two-thirds": {
    "flex-basis": "66%"
  },
  ".flex-basis-two-thirds\\!": {
    "flex-basis": "66% !important"
  },
  ".flex-basis-half": {
    "flex-basis": "50%"
  },
  ".flex-basis-half\\!": {
    "flex-basis": "50% !important"
  },
  ".flex-basis-full": {
    "flex-basis": "100%"
  },
  ".flex-basis-full\\!": {
    "flex-basis": "100% !important"
  },
  ".flex-flow-row-wrap": {
    "flex-flow": "row wrap"
  },
  ".flex-flow-row-wrap\\!": {
    "flex-flow": "row wrap !important"
  },
  ".justify-content-center": {
    "justify-content": "center"
  },
  ".justify-content-center\\!": {
    "justify-content": "center !important"
  },
  ".justify-content-end": {
    "justify-content": "flex-end"
  },
  ".justify-content-end\\!": {
    "justify-content": "flex-end !important"
  },
  ".sm-justify-content-end": {
    "@media (min-width: 576px)": {
      "justify-content": "flex-end"
    }
  },
  ".sm-justify-content-end\\!": {
    "@media (min-width: 576px)": {
      "justify-content": "flex-end !important"
    }
  },
  ".md-justify-content-end": {
    "@media (min-width: 768px)": {
      "justify-content": "flex-end"
    }
  },
  ".md-justify-content-end\\!": {
    "@media (min-width: 768px)": {
      "justify-content": "flex-end !important"
    }
  },
  ".lg-justify-content-end": {
    "@media (min-width: 992px)": {
      "justify-content": "flex-end"
    }
  },
  ".lg-justify-content-end\\!": {
    "@media (min-width: 992px)": {
      "justify-content": "flex-end !important"
    }
  },
  ".justify-content-space-between": {
    "justify-content": "space-between"
  },
  ".justify-content-space-between\\!": {
    "justify-content": "space-between !important"
  },
  ".md-justify-content-space-between": {
    "@media (min-width: 768px)": {
      "justify-content": "space-between"
    }
  },
  ".md-justify-content-space-between\\!": {
    "@media (min-width: 768px)": {
      "justify-content": "space-between !important"
    }
  },
  ".justify-content-start": {
    "justify-content": "flex-start"
  },
  ".justify-content-start\\!": {
    "justify-content": "flex-start !important"
  },
  ".sm-justify-content-start": {
    "@media (min-width: 576px)": {
      "justify-content": "flex-start"
    }
  },
  ".sm-justify-content-start\\!": {
    "@media (min-width: 576px)": {
      "justify-content": "flex-start !important"
    }
  },
  ".md-justify-content-start": {
    "@media (min-width: 768px)": {
      "justify-content": "flex-start"
    }
  },
  ".md-justify-content-start\\!": {
    "@media (min-width: 768px)": {
      "justify-content": "flex-start !important"
    }
  },
  ".lg-justify-content-start": {
    "@media (min-width: 992px)": {
      "justify-content": "flex-start"
    }
  },
  ".lg-justify-content-start\\!": {
    "@media (min-width: 992px)": {
      "justify-content": "flex-start !important"
    }
  },
  ".align-self-start": {
    "align-self": "flex-start"
  },
  ".align-self-start\\!": {
    "align-self": "flex-start !important"
  },
  ".align-self-end": {
    "align-self": "flex-end"
  },
  ".align-self-end\\!": {
    "align-self": "flex-end !important"
  },
  ".align-self-center": {
    "align-self": "center"
  },
  ".align-self-center\\!": {
    "align-self": "center !important"
  },
  ".sm-align-self-center": {
    "@media (min-width: 576px)": {
      "align-self": "center"
    }
  },
  ".sm-align-self-center\\!": {
    "@media (min-width: 576px)": {
      "align-self": "center !important"
    }
  },
  ".md-align-self-center": {
    "@media (min-width: 768px)": {
      "align-self": "center"
    }
  },
  ".md-align-self-center\\!": {
    "@media (min-width: 768px)": {
      "align-self": "center !important"
    }
  },
  ".align-self-baseline": {
    "align-self": "baseline"
  },
  ".align-self-baseline\\!": {
    "align-self": "baseline !important"
  },
  ".order-n1": {
    "order": "-1"
  },
  ".order-n1\\!": {
    "order": "-1 !important"
  },
  ".grid-tpl-rows-auto": {
    "grid-template-rows": "auto"
  },
  ".grid-tpl-rows-auto\\!": {
    "grid-template-rows": "auto !important"
  },
  ".grid-col-start-1": {
    "grid-column-start": "1"
  },
  ".grid-col-start-1\\!": {
    "grid-column-start": "1 !important"
  },
  ".grid-template-columns-2": {
    "grid-template-columns": "1fr 1fr"
  },
  ".grid-template-columns-2\\!": {
    "grid-template-columns": "1fr 1fr !important"
  },
  ".sm-grid-template-columns-2": {
    "@media (min-width: 576px)": {
      "grid-template-columns": "1fr 1fr"
    }
  },
  ".sm-grid-template-columns-2\\!": {
    "@media (min-width: 576px)": {
      "grid-template-columns": "1fr 1fr !important"
    }
  },
  ".md-grid-template-columns-2": {
    "@media (min-width: 768px)": {
      "grid-template-columns": "1fr 1fr"
    }
  },
  ".md-grid-template-columns-2\\!": {
    "@media (min-width: 768px)": {
      "grid-template-columns": "1fr 1fr !important"
    }
  },
  ".md-grid-template-columns-3": {
    "@media (min-width: 768px)": {
      "grid-template-columns": "repeat(3, 1fr)"
    }
  },
  ".md-grid-template-columns-3\\!": {
    "@media (min-width: 768px)": {
      "grid-template-columns": "repeat(3, 1fr) !important"
    }
  },
  ".grid-template-columns-4": {
    "grid-template-columns": "1fr 1fr 1fr 1fr"
  },
  ".grid-template-columns-4\\!": {
    "grid-template-columns": "1fr 1fr 1fr 1fr !important"
  },
  ".md-grid-template-columns-4": {
    "@media (min-width: 768px)": {
      "grid-template-columns": "repeat(4, 1fr)"
    }
  },
  ".md-grid-template-columns-4\\!": {
    "@media (min-width: 768px)": {
      "grid-template-columns": "repeat(4, 1fr) !important"
    }
  },
  ".lg-grid-template-columns-4": {
    "@media (min-width: 992px)": {
      "grid-template-columns": "repeat(4, 1fr)"
    }
  },
  ".lg-grid-template-columns-4\\!": {
    "@media (min-width: 992px)": {
      "grid-template-columns": "repeat(4, 1fr) !important"
    }
  },
  ".object-fit-contain": {
    "object-fit": "contain"
  },
  ".object-fit-contain\\!": {
    "object-fit": "contain !important"
  },
  ".list-style-none": {
    "list-style-type": "none"
  },
  ".list-style-none\\!": {
    "list-style-type": "none !important"
  },
  ".list-style-position-inside": {
    "list-style-position": "inside"
  },
  ".list-style-position-inside\\!": {
    "list-style-position": "inside !important"
  },
  ".opacity-0": {
    "opacity": "0"
  },
  ".opacity-0\\!": {
    "opacity": "0 !important"
  },
  ".opacity-3": {
    "opacity": "0.3"
  },
  ".opacity-3\\!": {
    "opacity": "0.3 !important"
  },
  ".opacity-4": {
    "opacity": "0.4"
  },
  ".opacity-4\\!": {
    "opacity": "0.4 !important"
  },
  ".opacity-5": {
    "opacity": "0.5"
  },
  ".opacity-5\\!": {
    "opacity": "0.5 !important"
  },
  ".opacity-6": {
    "opacity": "0.6"
  },
  ".opacity-6\\!": {
    "opacity": "0.6 !important"
  },
  ".opacity-7": {
    "opacity": "0.7"
  },
  ".opacity-7\\!": {
    "opacity": "0.7 !important"
  },
  ".opacity-10": {
    "opacity": "1"
  },
  ".opacity-10\\!": {
    "opacity": "1 !important"
  },
  ".outline-0": {
    "outline": "0"
  },
  ".outline-0\\!": {
    "outline": "0 !important"
  },
  ".outline-none": {
    "outline": "none"
  },
  ".outline-none\\!": {
    "outline": "none !important"
  },
  ".overflow-hidden\\!": {
    "overflow": "hidden !important"
  },
  ".overflow-x-auto\\!": {
    "overflow-x": "auto !important"
  },
  ".overflow-y-auto\\!": {
    "overflow-y": "auto !important"
  },
  ".overflow-x-hidden\\!": {
    "overflow-x": "hidden !important"
  },
  ".overflow-wrap-break": {
    "overflow-wrap": "break-word"
  },
  ".overflow-wrap-break\\!": {
    "overflow-wrap": "break-word !important"
  },
  ".overflow-wrap-anywhere": {
    "overflow-wrap": "anywhere"
  },
  ".overflow-wrap-anywhere\\!": {
    "overflow-wrap": "anywhere !important"
  },
  ".overflow-x-scroll\\!": {
    "overflow-x": "scroll !important"
  },
  ".overflow-scroll\\!": {
    "overflow": "scroll !important"
  },
  ".overflow-auto\\!": {
    "overflow": "auto !important"
  },
  ".overflow-visible\\!": {
    "overflow": "visible !important"
  },
  ".pointer-events-none\\!": {
    "pointer-events": "none !important"
  },
  ".pointer-events-auto\\!": {
    "pointer-events": "auto !important"
  },
  ".w-auto\\!": {
    "width": "auto !important"
  },
  ".w-2\\!": {
    "width": "0.25rem !important"
  },
  ".w-3\\!": {
    "width": "0.5rem !important"
  },
  ".w-4\\!": {
    "width": "0.75rem !important"
  },
  ".w-5\\!": {
    "width": "1rem !important"
  },
  ".w-6\\!": {
    "width": "1.5rem !important"
  },
  ".w-7\\!": {
    "width": "2rem !important"
  },
  ".w-8\\!": {
    "width": "2.5rem !important"
  },
  ".w-9\\!": {
    "width": "3rem !important"
  },
  ".w-10\\!": {
    "width": "3.5rem !important"
  },
  ".w-11\\!": {
    "width": "4rem !important"
  },
  ".w-12\\!": {
    "width": "5rem !important"
  },
  ".w-13\\!": {
    "width": "6rem !important"
  },
  ".w-15\\!": {
    "width": "7.5rem !important"
  },
  ".w-20\\!": {
    "width": "10rem !important"
  },
  ".w-28\\!": {
    "width": "14rem !important"
  },
  ".w-30\\!": {
    "width": "15rem !important"
  },
  ".w-31\\!": {
    "width": "15.5rem !important"
  },
  ".w-eighth": {
    "width": "12.5%"
  },
  ".w-eighth\\!": {
    "width": "12.5% !important"
  },
  ".w-5p": {
    "width": "5%"
  },
  ".w-5p\\!": {
    "width": "5% !important"
  },
  ".w-10p": {
    "width": "10%"
  },
  ".w-10p\\!": {
    "width": "10% !important"
  },
  ".w-15p": {
    "width": "15%"
  },
  ".w-15p\\!": {
    "width": "15% !important"
  },
  ".w-20p": {
    "width": "20%"
  },
  ".w-20p\\!": {
    "width": "20% !important"
  },
  ".w-30p": {
    "width": "30%"
  },
  ".w-30p\\!": {
    "width": "30% !important"
  },
  ".w-40p": {
    "width": "40%"
  },
  ".w-40p\\!": {
    "width": "40% !important"
  },
  ".w-quarter": {
    "width": "25%"
  },
  ".w-quarter\\!": {
    "width": "25% !important"
  },
  ".w-half": {
    "width": "50%"
  },
  ".w-half\\!": {
    "width": "50% !important"
  },
  ".w-70p": {
    "width": "70%"
  },
  ".w-70p\\!": {
    "width": "70% !important"
  },
  ".w-85p": {
    "width": "85%"
  },
  ".w-85p\\!": {
    "width": "85% !important"
  },
  ".w-90p": {
    "width": "90%"
  },
  ".w-90p\\!": {
    "width": "90% !important"
  },
  ".w-full\\!": {
    "width": "100% !important"
  },
  ".w-grid-size-30": {
    "width": "15rem"
  },
  ".w-grid-size-30\\!": {
    "width": "15rem !important"
  },
  ".w-grid-size-40": {
    "width": "20rem"
  },
  ".w-grid-size-40\\!": {
    "width": "20rem !important"
  },
  ".sm-w-full": {
    "@media (min-width: 576px)": {
      "width": "100%"
    }
  },
  ".sm-w-full\\!": {
    "@media (min-width: 576px)": {
      "width": "100% !important"
    }
  },
  ".md-w-full": {
    "@media (min-width: 768px)": {
      "width": "100%"
    }
  },
  ".md-w-full\\!": {
    "@media (min-width: 768px)": {
      "width": "100% !important"
    }
  },
  ".lg-w-full": {
    "@media (min-width: 992px)": {
      "width": "100%"
    }
  },
  ".lg-w-full\\!": {
    "@media (min-width: 992px)": {
      "width": "100% !important"
    }
  },
  ".w-max-content": {
    "width": "max-content"
  },
  ".w-max-content\\!": {
    "width": "max-content !important"
  },
  ".layout-w-limited": {
    "max-width": "1006px"
  },
  ".layout-w-limited\\!": {
    "max-width": "1006px !important"
  },
  ".max-w-container-xl": {
    "max-width": "1280px"
  },
  ".max-w-container-xl\\!": {
    "max-width": "1280px !important"
  },
  ".h-auto\\!": {
    "height": "auto !important"
  },
  ".h-0\\!": {
    "height": "0 !important"
  },
  ".h-2\\!": {
    "height": "0.25rem !important"
  },
  ".h-3\\!": {
    "height": "0.5rem !important"
  },
  ".h-4\\!": {
    "height": "0.75rem !important"
  },
  ".h-5\\!": {
    "height": "1rem !important"
  },
  ".h-6\\!": {
    "height": "1.5rem !important"
  },
  ".h-7\\!": {
    "height": "2rem !important"
  },
  ".h-8\\!": {
    "height": "2.5rem !important"
  },
  ".h-9\\!": {
    "height": "3rem !important"
  },
  ".h-10\\!": {
    "height": "3.5rem !important"
  },
  ".h-11\\!": {
    "height": "4rem !important"
  },
  ".h-11-5\\!": {
    "height": "4.5rem !important"
  },
  ".h-13\\!": {
    "height": "6rem !important"
  },
  ".h-full\\!": {
    "height": "100% !important"
  },
  ".h-100vh": {
    "height": "100vh"
  },
  ".h-100vh\\!": {
    "height": "100vh !important"
  },
  ".sm-w-auto": {
    "@media (min-width: 576px)": {
      "width": "auto"
    }
  },
  ".sm-w-auto\\!": {
    "@media (min-width: 576px)": {
      "width": "auto !important"
    }
  },
  ".sm-w-half": {
    "@media (min-width: 576px)": {
      "width": "50%"
    }
  },
  ".sm-w-half\\!": {
    "@media (min-width: 576px)": {
      "width": "50% !important"
    }
  },
  ".sm-w-25p": {
    "@media (min-width: 576px)": {
      "width": "25%"
    }
  },
  ".sm-w-25p\\!": {
    "@media (min-width: 576px)": {
      "width": "25% !important"
    }
  },
  ".sm-w-30p": {
    "@media (min-width: 576px)": {
      "width": "30%"
    }
  },
  ".sm-w-30p\\!": {
    "@media (min-width: 576px)": {
      "width": "30% !important"
    }
  },
  ".sm-w-40p": {
    "@media (min-width: 576px)": {
      "width": "40%"
    }
  },
  ".sm-w-40p\\!": {
    "@media (min-width: 576px)": {
      "width": "40% !important"
    }
  },
  ".sm-w-75p": {
    "@media (min-width: 576px)": {
      "width": "75%"
    }
  },
  ".sm-w-75p\\!": {
    "@media (min-width: 576px)": {
      "width": "75% !important"
    }
  },
  ".md-h-9": {
    "@media (min-width: 768px)": {
      "height": "3rem"
    }
  },
  ".md-h-9\\!": {
    "@media (min-width: 768px)": {
      "height": "3rem !important"
    }
  },
  ".md-w-15": {
    "@media (min-width: 768px)": {
      "width": "7.5rem"
    }
  },
  ".md-w-15\\!": {
    "@media (min-width: 768px)": {
      "width": "7.5rem !important"
    }
  },
  ".md-w-20": {
    "@media (min-width: 768px)": {
      "width": "10rem"
    }
  },
  ".md-w-20\\!": {
    "@media (min-width: 768px)": {
      "width": "10rem !important"
    }
  },
  ".md-w-30": {
    "@media (min-width: 768px)": {
      "width": "15rem"
    }
  },
  ".md-w-30\\!": {
    "@media (min-width: 768px)": {
      "width": "15rem !important"
    }
  },
  ".md-w-half": {
    "@media (min-width: 768px)": {
      "width": "50%"
    }
  },
  ".md-w-half\\!": {
    "@media (min-width: 768px)": {
      "width": "50% !important"
    }
  },
  ".lg-w-half": {
    "@media (min-width: 992px)": {
      "width": "50%"
    }
  },
  ".lg-w-half\\!": {
    "@media (min-width: 992px)": {
      "width": "50% !important"
    }
  },
  ".md-w-auto": {
    "@media (min-width: 768px)": {
      "width": "auto"
    }
  },
  ".md-w-auto\\!": {
    "@media (min-width: 768px)": {
      "width": "auto !important"
    }
  },
  ".md-w-50p": {
    "@media (min-width: 768px)": {
      "width": "50%"
    }
  },
  ".md-w-50p\\!": {
    "@media (min-width: 768px)": {
      "width": "50% !important"
    }
  },
  ".lg-w-1px": {
    "@media (min-width: 992px)": {
      "width": "1px"
    }
  },
  ".lg-w-1px\\!": {
    "@media (min-width: 992px)": {
      "width": "1px !important"
    }
  },
  ".lg-w-auto": {
    "@media (min-width: 992px)": {
      "width": "auto"
    }
  },
  ".lg-w-auto\\!": {
    "@media (min-width: 992px)": {
      "width": "auto !important"
    }
  },
  ".lg-w-25p": {
    "@media (min-width: 992px)": {
      "width": "25%"
    }
  },
  ".lg-w-25p\\!": {
    "@media (min-width: 992px)": {
      "width": "25% !important"
    }
  },
  ".lg-w-30p": {
    "@media (min-width: 992px)": {
      "width": "30%"
    }
  },
  ".lg-w-30p\\!": {
    "@media (min-width: 992px)": {
      "width": "30% !important"
    }
  },
  ".lg-w-40p": {
    "@media (min-width: 992px)": {
      "width": "40%"
    }
  },
  ".lg-w-40p\\!": {
    "@media (min-width: 992px)": {
      "width": "40% !important"
    }
  },
  ".lg-w-50p": {
    "@media (min-width: 992px)": {
      "width": "50%"
    }
  },
  ".lg-w-50p\\!": {
    "@media (min-width: 992px)": {
      "width": "50% !important"
    }
  },
  ".min-w-0\\!": {
    "min-width": "0 !important"
  },
  ".min-w-1\\!": {
    "min-width": "0.125rem !important"
  },
  ".min-w-2\\!": {
    "min-width": "0.25rem !important"
  },
  ".min-w-3\\!": {
    "min-width": "0.5rem !important"
  },
  ".min-w-4\\!": {
    "min-width": "0.75rem !important"
  },
  ".min-w-5\\!": {
    "min-width": "1rem !important"
  },
  ".min-w-6\\!": {
    "min-width": "1.5rem !important"
  },
  ".min-w-7\\!": {
    "min-width": "2rem !important"
  },
  ".min-w-8\\!": {
    "min-width": "2.5rem !important"
  },
  ".min-w-9\\!": {
    "min-width": "3rem !important"
  },
  ".min-w-10\\!": {
    "min-width": "3.5rem !important"
  },
  ".min-w-20\\!": {
    "min-width": "10rem !important"
  },
  ".min-w-33": {
    "min-width": "16.5rem"
  },
  ".min-w-33\\!": {
    "min-width": "16.5rem !important"
  },
  ".min-w-full\\!": {
    "min-width": "100% !important"
  },
  ".min-w-fit-content": {
    "min-width": "fit-content"
  },
  ".min-w-fit-content\\!": {
    "min-width": "fit-content !important"
  },
  ".min-h-0\\!": {
    "min-height": "0 !important"
  },
  ".min-h-5\\!": {
    "min-height": "1rem !important"
  },
  ".min-h-6\\!": {
    "min-height": "1.5rem !important"
  },
  ".min-h-7\\!": {
    "min-height": "2rem !important"
  },
  ".min-h-8\\!": {
    "min-height": "2.5rem !important"
  },
  ".min-h-100vh": {
    "min-height": "100vh"
  },
  ".min-h-100vh\\!": {
    "min-height": "100vh !important"
  },
  ".max-w-0\\!": {
    "max-width": "0 !important"
  },
  ".max-w-12\\!": {
    "max-width": "5rem !important"
  },
  ".max-w-15\\!": {
    "max-width": "7.5rem !important"
  },
  ".max-w-20\\!": {
    "max-width": "10rem !important"
  },
  ".max-w-26\\!": {
    "max-width": "13rem !important"
  },
  ".max-w-30\\!": {
    "max-width": "15rem !important"
  },
  ".max-w-34\\!": {
    "max-width": "17rem !important"
  },
  ".max-w-37": {
    "max-width": "18.5rem"
  },
  ".max-w-37\\!": {
    "max-width": "18.5rem !important"
  },
  ".max-w-48\\!": {
    "max-width": "24rem !important"
  },
  ".max-w-62\\!": {
    "max-width": "31rem !important"
  },
  ".max-w-75\\!": {
    "max-width": "37.5rem !important"
  },
  ".max-w-80\\!": {
    "max-width": "40rem !important"
  },
  ".max-w-88\\!": {
    "max-width": "44rem !important"
  },
  ".max-w-none\\!": {
    "max-width": "none !important"
  },
  ".max-h-none\\!": {
    "max-height": "none !important"
  },
  ".max-w-full\\!": {
    "max-width": "100% !important"
  },
  ".max-w-max-content": {
    "max-width": "max-content"
  },
  ".max-w-max-content\\!": {
    "max-width": "max-content !important"
  },
  ".max-h-full\\!": {
    "max-height": "100% !important"
  },
  ".max-w-100vw": {
    "max-width": "100vw"
  },
  ".max-w-100vw\\!": {
    "max-width": "100vw !important"
  },
  ".max-w-50p": {
    "max-width": "50%"
  },
  ".max-w-50p\\!": {
    "max-width": "50% !important"
  },
  ".md-max-w-26": {
    "@media (min-width: 768px)": {
      "max-width": "13rem"
    }
  },
  ".md-max-w-26\\!": {
    "@media (min-width: 768px)": {
      "max-width": "13rem !important"
    }
  },
  ".md-max-w-15p": {
    "@media (min-width: 768px)": {
      "max-width": "15%"
    }
  },
  ".md-max-w-15p\\!": {
    "@media (min-width: 768px)": {
      "max-width": "15% !important"
    }
  },
  ".md-max-w-30p": {
    "@media (min-width: 768px)": {
      "max-width": "30%"
    }
  },
  ".md-max-w-30p\\!": {
    "@media (min-width: 768px)": {
      "max-width": "30% !important"
    }
  },
  ".md-max-w-50p": {
    "@media (min-width: 768px)": {
      "max-width": "50%"
    }
  },
  ".md-max-w-50p\\!": {
    "@media (min-width: 768px)": {
      "max-width": "50% !important"
    }
  },
  ".md-max-w-70p": {
    "@media (min-width: 768px)": {
      "max-width": "70%"
    }
  },
  ".md-max-w-70p\\!": {
    "@media (min-width: 768px)": {
      "max-width": "70% !important"
    }
  },
  ".lg-max-w-80p": {
    "@media (min-width: 992px)": {
      "max-width": "80%"
    }
  },
  ".lg-max-w-80p\\!": {
    "@media (min-width: 992px)": {
      "max-width": "80% !important"
    }
  },
  ".lg-max-w-50p": {
    "@media (min-width: 992px)": {
      "max-width": "50%"
    }
  },
  ".lg-max-w-50p\\!": {
    "@media (min-width: 992px)": {
      "max-width": "50% !important"
    }
  },
  ".p-0\\!": {
    "padding": "0 !important"
  },
  ".p-1\\!": {
    "padding": "0.125rem !important"
  },
  ".p-2\\!": {
    "padding": "0.25rem !important"
  },
  ".p-3\\!": {
    "padding": "0.5rem !important"
  },
  ".p-4\\!": {
    "padding": "0.75rem !important"
  },
  ".p-5\\!": {
    "padding": "1rem !important"
  },
  ".p-6\\!": {
    "padding": "1.5rem !important"
  },
  ".p-7\\!": {
    "padding": "2rem !important"
  },
  ".p-9\\!": {
    "padding": "3rem !important"
  },
  ".p-13\\!": {
    "padding": "6rem !important"
  },
  ".px-0\\!": {
    "padding-left": "0 !important",
    "padding-right": "0 !important"
  },
  ".px-1\\!": {
    "padding-left": "0.125rem !important",
    "padding-right": "0.125rem !important"
  },
  ".px-2\\!": {
    "padding-left": "0.25rem !important",
    "padding-right": "0.25rem !important"
  },
  ".px-3\\!": {
    "padding-left": "0.5rem !important",
    "padding-right": "0.5rem !important"
  },
  ".px-4\\!": {
    "padding-left": "0.75rem !important",
    "padding-right": "0.75rem !important"
  },
  ".px-5\\!": {
    "padding-left": "1rem !important",
    "padding-right": "1rem !important"
  },
  ".px-6\\!": {
    "padding-left": "1.5rem !important",
    "padding-right": "1.5rem !important"
  },
  ".px-7\\!": {
    "padding-left": "2rem !important",
    "padding-right": "2rem !important"
  },
  ".lg-px-7": {
    "@media (min-width: 992px)": {
      "padding-left": "2rem",
      "padding-right": "2rem"
    }
  },
  ".lg-px-7\\!": {
    "@media (min-width: 992px)": {
      "padding-left": "2rem !important",
      "padding-right": "2rem !important"
    }
  },
  ".px-8\\!": {
    "padding-left": "2.5rem !important",
    "padding-right": "2.5rem !important"
  },
  ".px-9\\!": {
    "padding-left": "3rem !important",
    "padding-right": "3rem !important"
  },
  ".pr-0\\!": {
    "padding-right": "0 !important"
  },
  ".pr-1\\!": {
    "padding-right": "0.125rem !important"
  },
  ".pr-2\\!": {
    "padding-right": "0.25rem !important"
  },
  ".pr-3\\!": {
    "padding-right": "0.5rem !important"
  },
  ".pr-4\\!": {
    "padding-right": "0.75rem !important"
  },
  ".pr-5\\!": {
    "padding-right": "1rem !important"
  },
  ".pr-6\\!": {
    "padding-right": "1.5rem !important"
  },
  ".pr-7\\!": {
    "padding-right": "2rem !important"
  },
  ".pr-8\\!": {
    "padding-right": "2.5rem !important"
  },
  ".pr-9\\!": {
    "padding-right": "3rem !important"
  },
  ".pr-10\\!": {
    "padding-right": "3.5rem !important"
  },
  ".pl-0\\!": {
    "padding-left": "0 !important"
  },
  ".pl-1\\!": {
    "padding-left": "0.125rem !important"
  },
  ".pl-2\\!": {
    "padding-left": "0.25rem !important"
  },
  ".pl-3\\!": {
    "padding-left": "0.5rem !important"
  },
  ".pl-4\\!": {
    "padding-left": "0.75rem !important"
  },
  ".pl-5\\!": {
    "padding-left": "1rem !important"
  },
  ".pl-6\\!": {
    "padding-left": "1.5rem !important"
  },
  ".pl-7\\!": {
    "padding-left": "2rem !important"
  },
  ".pl-8\\!": {
    "padding-left": "2.5rem !important"
  },
  ".pl-9\\!": {
    "padding-left": "3rem !important"
  },
  ".pl-10\\!": {
    "padding-left": "3.5rem !important"
  },
  ".pl-11\\!": {
    "padding-left": "4rem !important"
  },
  ".pl-11-5\\!": {
    "padding-left": "4.5rem !important"
  },
  ".pl-12\\!": {
    "padding-left": "5rem !important"
  },
  ".pt-0\\!": {
    "padding-top": "0 !important"
  },
  ".pt-1\\!": {
    "padding-top": "0.125rem !important"
  },
  ".pt-2\\!": {
    "padding-top": "0.25rem !important"
  },
  ".pt-3\\!": {
    "padding-top": "0.5rem !important"
  },
  ".pt-4\\!": {
    "padding-top": "0.75rem !important"
  },
  ".pt-5\\!": {
    "padding-top": "1rem !important"
  },
  ".pt-6\\!": {
    "padding-top": "1.5rem !important"
  },
  ".pt-7\\!": {
    "padding-top": "2rem !important"
  },
  ".pt-8\\!": {
    "padding-top": "2.5rem !important"
  },
  ".pt-9\\!": {
    "padding-top": "3rem !important"
  },
  ".pt-11\\!": {
    "padding-top": "4rem !important"
  },
  ".pt-12\\!": {
    "padding-top": "5rem !important"
  },
  ".pt-13\\!": {
    "padding-top": "6rem !important"
  },
  ".md-pt-12": {
    "@media (min-width: 768px)": {
      "padding-top": "5rem"
    }
  },
  ".md-pt-12\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "5rem !important"
    }
  },
  ".pb-0\\!": {
    "padding-bottom": "0 !important"
  },
  ".pb-1\\!": {
    "padding-bottom": "0.125rem !important"
  },
  ".pb-2\\!": {
    "padding-bottom": "0.25rem !important"
  },
  ".pb-3\\!": {
    "padding-bottom": "0.5rem !important"
  },
  ".pb-4\\!": {
    "padding-bottom": "0.75rem !important"
  },
  ".pb-5\\!": {
    "padding-bottom": "1rem !important"
  },
  ".pb-6\\!": {
    "padding-bottom": "1.5rem !important"
  },
  ".pb-7\\!": {
    "padding-bottom": "2rem !important"
  },
  ".pb-8\\!": {
    "padding-bottom": "2.5rem !important"
  },
  ".pb-9\\!": {
    "padding-bottom": "3rem !important"
  },
  ".pb-11\\!": {
    "padding-bottom": "4rem !important"
  },
  ".pb-13\\!": {
    "padding-bottom": "6rem !important"
  },
  ".py-0\\!": {
    "padding-top": "0 !important",
    "padding-bottom": "0 !important"
  },
  ".py-1\\!": {
    "padding-top": "0.125rem !important",
    "padding-bottom": "0.125rem !important"
  },
  ".py-2\\!": {
    "padding-top": "0.25rem !important",
    "padding-bottom": "0.25rem !important"
  },
  ".py-3\\!": {
    "padding-top": "0.5rem !important",
    "padding-bottom": "0.5rem !important"
  },
  ".py-4\\!": {
    "padding-top": "0.75rem !important",
    "padding-bottom": "0.75rem !important"
  },
  ".py-5\\!": {
    "padding-top": "1rem !important",
    "padding-bottom": "1rem !important"
  },
  ".py-6\\!": {
    "padding-top": "1.5rem !important",
    "padding-bottom": "1.5rem !important"
  },
  ".py-7\\!": {
    "padding-top": "2rem !important",
    "padding-bottom": "2rem !important"
  },
  ".py-8\\!": {
    "padding-top": "2.5rem !important",
    "padding-bottom": "2.5rem !important"
  },
  ".py-13\\!": {
    "padding-top": "6rem !important",
    "padding-bottom": "6rem !important"
  },
  ".m-0\\!": {
    "margin": "0 !important"
  },
  ".m-2\\!": {
    "margin": "0.25rem !important"
  },
  ".m-3\\!": {
    "margin": "0.5rem !important"
  },
  ".m-4\\!": {
    "margin": "0.75rem !important"
  },
  ".m-5\\!": {
    "margin": "1rem !important"
  },
  ".m-7\\!": {
    "margin": "2rem !important"
  },
  ".m-auto\\!": {
    "margin": "auto !important"
  },
  ".mt-auto\\!": {
    "margin-top": "auto !important"
  },
  ".mt-0\\!": {
    "margin-top": "0 !important"
  },
  ".mt-1\\!": {
    "margin-top": "0.125rem !important"
  },
  ".mt-n1": {
    "margin-top": "-0.125rem"
  },
  ".mt-n1\\!": {
    "margin-top": "-0.125rem !important"
  },
  ".mt-n5": {
    "margin-top": "-1rem"
  },
  ".mt-n5\\!": {
    "margin-top": "-1rem !important"
  },
  ".md-mt-n2": {
    "@media (min-width: 768px)": {
      "margin-top": "-0.25rem"
    }
  },
  ".md-mt-n2\\!": {
    "@media (min-width: 768px)": {
      "margin-top": "-0.25rem !important"
    }
  },
  ".mt-2\\!": {
    "margin-top": "0.25rem !important"
  },
  ".mt-n2": {
    "margin-top": "-0.25rem"
  },
  ".mt-n2\\!": {
    "margin-top": "-0.25rem !important"
  },
  ".mt-3\\!": {
    "margin-top": "0.5rem !important"
  },
  ".mt-n3": {
    "margin-top": "-0.5rem"
  },
  ".mt-n3\\!": {
    "margin-top": "-0.5rem !important"
  },
  ".mt-4\\!": {
    "margin-top": "0.75rem !important"
  },
  ".mt-5\\!": {
    "margin-top": "1rem !important"
  },
  ".mt-6\\!": {
    "margin-top": "1.5rem !important"
  },
  ".mt-7\\!": {
    "margin-top": "2rem !important"
  },
  ".mt-8\\!": {
    "margin-top": "2.5rem !important"
  },
  ".mt-9\\!": {
    "margin-top": "3rem !important"
  },
  ".mt-11\\!": {
    "margin-top": "4rem !important"
  },
  ".md-mt-11": {
    "@media (min-width: 768px)": {
      "margin-top": "4rem"
    }
  },
  ".md-mt-11\\!": {
    "@media (min-width: 768px)": {
      "margin-top": "4rem !important"
    }
  },
  ".mr-auto\\!": {
    "margin-right": "auto !important"
  },
  ".md-mr-auto": {
    "@media (min-width: 768px)": {
      "margin-right": "auto"
    }
  },
  ".md-mr-auto\\!": {
    "@media (min-width: 768px)": {
      "margin-right": "auto !important"
    }
  },
  ".mr-0\\!": {
    "margin-right": "0 !important"
  },
  ".mr-1\\!": {
    "margin-right": "0.125rem !important"
  },
  ".mr-n1": {
    "margin-right": "-0.125rem"
  },
  ".mr-n1\\!": {
    "margin-right": "-0.125rem !important"
  },
  ".mr-n2": {
    "margin-right": "-0.25rem"
  },
  ".mr-n2\\!": {
    "margin-right": "-0.25rem !important"
  },
  ".mr-2\\!": {
    "margin-right": "0.25rem !important"
  },
  ".mr-3\\!": {
    "margin-right": "0.5rem !important"
  },
  ".mr-n3": {
    "margin-right": "-0.5rem"
  },
  ".mr-n3\\!": {
    "margin-right": "-0.5rem !important"
  },
  ".mr-4\\!": {
    "margin-right": "0.75rem !important"
  },
  ".mr-n4": {
    "margin-right": "-0.75rem"
  },
  ".mr-n4\\!": {
    "margin-right": "-0.75rem !important"
  },
  ".mr-5\\!": {
    "margin-right": "1rem !important"
  },
  ".mr-6\\!": {
    "margin-right": "1.5rem !important"
  },
  ".mr-7\\!": {
    "margin-right": "2rem !important"
  },
  ".mr-5p": {
    "margin-right": "5%"
  },
  ".mr-5p\\!": {
    "margin-right": "5% !important"
  },
  ".sm-mr-3": {
    "@media (min-width: 576px)": {
      "margin-right": "0.5rem"
    }
  },
  ".sm-mr-3\\!": {
    "@media (min-width: 576px)": {
      "margin-right": "0.5rem !important"
    }
  },
  ".mb-auto\\!": {
    "margin-bottom": "auto !important"
  },
  ".mb-0\\!": {
    "margin-bottom": "0 !important"
  },
  ".mb-1\\!": {
    "margin-bottom": "0.125rem !important"
  },
  ".mb-n1": {
    "margin-bottom": "-0.125rem"
  },
  ".mb-n1\\!": {
    "margin-bottom": "-0.125rem !important"
  },
  ".mb-2\\!": {
    "margin-bottom": "0.25rem !important"
  },
  ".mb-n2": {
    "margin-bottom": "-0.25rem"
  },
  ".mb-n2\\!": {
    "margin-bottom": "-0.25rem !important"
  },
  ".mb-3\\!": {
    "margin-bottom": "0.5rem !important"
  },
  ".mb-n3": {
    "margin-bottom": "-0.5rem"
  },
  ".mb-n3\\!": {
    "margin-bottom": "-0.5rem !important"
  },
  ".mb-4\\!": {
    "margin-bottom": "0.75rem !important"
  },
  ".mb-n4": {
    "margin-bottom": "-0.75rem"
  },
  ".mb-n4\\!": {
    "margin-bottom": "-0.75rem !important"
  },
  ".mb-5\\!": {
    "margin-bottom": "1rem !important"
  },
  ".mb-n5": {
    "margin-bottom": "-1rem"
  },
  ".mb-n5\\!": {
    "margin-bottom": "-1rem !important"
  },
  ".mb-6\\!": {
    "margin-bottom": "1.5rem !important"
  },
  ".mb-n6": {
    "margin-bottom": "-1.5rem"
  },
  ".mb-n6\\!": {
    "margin-bottom": "-1.5rem !important"
  },
  ".mb-7\\!": {
    "margin-bottom": "2rem !important"
  },
  ".mb-n7": {
    "margin-bottom": "-2rem"
  },
  ".mb-n7\\!": {
    "margin-bottom": "-2rem !important"
  },
  ".mb-8\\!": {
    "margin-bottom": "2.5rem !important"
  },
  ".mb-n8": {
    "margin-bottom": "-2.5rem"
  },
  ".mb-n8\\!": {
    "margin-bottom": "-2.5rem !important"
  },
  ".mb-9\\!": {
    "margin-bottom": "3rem !important"
  },
  ".mb-11\\!": {
    "margin-bottom": "4rem !important"
  },
  ".mb-12\\!": {
    "margin-bottom": "5rem !important"
  },
  ".ml-auto\\!": {
    "margin-left": "auto !important"
  },
  ".sm-ml-auto": {
    "@media (min-width: 576px)": {
      "margin-left": "auto"
    }
  },
  ".sm-ml-auto\\!": {
    "@media (min-width: 576px)": {
      "margin-left": "auto !important"
    }
  },
  ".ml-0\\!": {
    "margin-left": "0 !important"
  },
  ".ml-1\\!": {
    "margin-left": "0.125rem !important"
  },
  ".ml-n1": {
    "margin-left": "-0.125rem"
  },
  ".ml-n1\\!": {
    "margin-left": "-0.125rem !important"
  },
  ".ml-2\\!": {
    "margin-left": "0.25rem !important"
  },
  ".ml-n2": {
    "margin-left": "-0.25rem"
  },
  ".ml-n2\\!": {
    "margin-left": "-0.25rem !important"
  },
  ".ml-3\\!": {
    "margin-left": "0.5rem !important"
  },
  ".ml-n3": {
    "margin-left": "-0.5rem"
  },
  ".ml-n3\\!": {
    "margin-left": "-0.5rem !important"
  },
  ".ml-4\\!": {
    "margin-left": "0.75rem !important"
  },
  ".ml-n4": {
    "margin-left": "-0.75rem"
  },
  ".ml-n4\\!": {
    "margin-left": "-0.75rem !important"
  },
  ".ml-5\\!": {
    "margin-left": "1rem !important"
  },
  ".ml-6\\!": {
    "margin-left": "1.5rem !important"
  },
  ".ml-7\\!": {
    "margin-left": "2rem !important"
  },
  ".ml-11\\!": {
    "margin-left": "4rem !important"
  },
  ".my-auto\\!": {
    "margin-top": "auto !important",
    "margin-bottom": "auto !important"
  },
  ".my-0\\!": {
    "margin-top": "0 !important",
    "margin-bottom": "0 !important"
  },
  ".my-1\\!": {
    "margin-top": "0.125rem !important",
    "margin-bottom": "0.125rem !important"
  },
  ".my-2\\!": {
    "margin-top": "0.25rem !important",
    "margin-bottom": "0.25rem !important"
  },
  ".my-3\\!": {
    "margin-top": "0.5rem !important",
    "margin-bottom": "0.5rem !important"
  },
  ".my-4\\!": {
    "margin-top": "0.75rem !important",
    "margin-bottom": "0.75rem !important"
  },
  ".my-5\\!": {
    "margin-top": "1rem !important",
    "margin-bottom": "1rem !important"
  },
  ".my-6\\!": {
    "margin-top": "1.5rem !important",
    "margin-bottom": "1.5rem !important"
  },
  ".my-7\\!": {
    "margin-top": "2rem !important",
    "margin-bottom": "2rem !important"
  },
  ".my-8\\!": {
    "margin-top": "2.5rem !important",
    "margin-bottom": "2.5rem !important"
  },
  ".my-9\\!": {
    "margin-top": "3rem !important",
    "margin-bottom": "3rem !important"
  },
  ".my-11\\!": {
    "margin-top": "4rem !important",
    "margin-bottom": "4rem !important"
  },
  ".my-12\\!": {
    "margin-top": "5rem !important",
    "margin-bottom": "5rem !important"
  },
  ".mx-auto\\!": {
    "margin-left": "auto !important",
    "margin-right": "auto !important"
  },
  ".mx-0\\!": {
    "margin-left": "0 !important",
    "margin-right": "0 !important"
  },
  ".mx-1\\!": {
    "margin-left": "0.125rem !important",
    "margin-right": "0.125rem !important"
  },
  ".mx-2\\!": {
    "margin-left": "0.25rem !important",
    "margin-right": "0.25rem !important"
  },
  ".mx-3\\!": {
    "margin-left": "0.5rem !important",
    "margin-right": "0.5rem !important"
  },
  ".mx-4\\!": {
    "margin-left": "0.75rem !important",
    "margin-right": "0.75rem !important"
  },
  ".mx-5\\!": {
    "margin-left": "1rem !important",
    "margin-right": "1rem !important"
  },
  ".mx-6\\!": {
    "margin-left": "1.5rem !important",
    "margin-right": "1.5rem !important"
  },
  ".mx-7\\!": {
    "margin-left": "2rem !important",
    "margin-right": "2rem !important"
  },
  ".mx-8\\!": {
    "margin-left": "2.5rem !important",
    "margin-right": "2.5rem !important"
  },
  ".my-n1": {
    "margin-top": "-0.125rem",
    "margin-bottom": "-0.125rem"
  },
  ".my-n1\\!": {
    "margin-top": "-0.125rem !important",
    "margin-bottom": "-0.125rem !important"
  },
  ".mx-n1": {
    "margin-left": "-0.125rem",
    "margin-right": "-0.125rem"
  },
  ".mx-n1\\!": {
    "margin-left": "-0.125rem !important",
    "margin-right": "-0.125rem !important"
  },
  ".my-n2": {
    "margin-top": "-0.25rem",
    "margin-bottom": "-0.25rem"
  },
  ".my-n2\\!": {
    "margin-top": "-0.25rem !important",
    "margin-bottom": "-0.25rem !important"
  },
  ".mx-n2": {
    "margin-left": "-0.25rem",
    "margin-right": "-0.25rem"
  },
  ".mx-n2\\!": {
    "margin-left": "-0.25rem !important",
    "margin-right": "-0.25rem !important"
  },
  ".my-n3": {
    "margin-top": "-0.5rem",
    "margin-bottom": "-0.5rem"
  },
  ".my-n3\\!": {
    "margin-top": "-0.5rem !important",
    "margin-bottom": "-0.5rem !important"
  },
  ".mx-n3": {
    "margin-left": "-0.5rem",
    "margin-right": "-0.5rem"
  },
  ".mx-n3\\!": {
    "margin-left": "-0.5rem !important",
    "margin-right": "-0.5rem !important"
  },
  ".my-n4": {
    "margin-top": "-0.75rem",
    "margin-bottom": "-0.75rem"
  },
  ".my-n4\\!": {
    "margin-top": "-0.75rem !important",
    "margin-bottom": "-0.75rem !important"
  },
  ".mx-n4": {
    "margin-left": "-0.75rem",
    "margin-right": "-0.75rem"
  },
  ".mx-n4\\!": {
    "margin-left": "-0.75rem !important",
    "margin-right": "-0.75rem !important"
  },
  ".mx-n5": {
    "margin-left": "-1rem",
    "margin-right": "-1rem"
  },
  ".mx-n5\\!": {
    "margin-left": "-1rem !important",
    "margin-right": "-1rem !important"
  },
  ".mx-n6": {
    "margin-left": "-1.5rem",
    "margin-right": "-1.5rem"
  },
  ".mx-n6\\!": {
    "margin-left": "-1.5rem !important",
    "margin-right": "-1.5rem !important"
  },
  ".gap-x-3 > * + *": {
    "margin-left": "0.5rem"
  },
  ".gap-x-3\\! > * + *": {
    "margin-left": "0.5rem !important"
  },
  ".gap-x-5 > * + *": {
    "margin-left": "1rem"
  },
  ".gap-x-5\\! > * + *": {
    "margin-left": "1rem !important"
  },
  ".gap-y-3 > * + *": {
    "margin-top": "0.5rem"
  },
  ".gap-y-3\\! > * + *": {
    "margin-top": "0.5rem !important"
  },
  ".gap-1\\!": {
    "gap": "0.125rem !important"
  },
  ".gap-2\\!": {
    "gap": "0.25rem !important"
  },
  ".gap-3\\!": {
    "gap": "0.5rem !important"
  },
  ".sm-gap-3": {
    "@media (min-width: 576px)": {
      "gap": "0.5rem"
    }
  },
  ".sm-gap-3\\!": {
    "@media (min-width: 576px)": {
      "gap": "0.5rem !important"
    }
  },
  ".gap-4\\!": {
    "gap": "0.75rem !important"
  },
  ".gap-5\\!": {
    "gap": "1rem !important"
  },
  ".gap-6\\!": {
    "gap": "1.5rem !important"
  },
  ".gap-7\\!": {
    "gap": "2rem !important"
  },
  ".column-gap-1": {
    "column-gap": "0.125rem"
  },
  ".column-gap-1\\!": {
    "column-gap": "0.125rem !important"
  },
  ".column-gap-2": {
    "column-gap": "0.25rem"
  },
  ".column-gap-2\\!": {
    "column-gap": "0.25rem !important"
  },
  ".column-gap-3": {
    "column-gap": "0.5rem"
  },
  ".column-gap-3\\!": {
    "column-gap": "0.5rem !important"
  },
  ".column-gap-4": {
    "column-gap": "0.75rem"
  },
  ".column-gap-4\\!": {
    "column-gap": "0.75rem !important"
  },
  ".column-gap-5": {
    "column-gap": "1rem"
  },
  ".column-gap-5\\!": {
    "column-gap": "1rem !important"
  },
  ".column-gap-6": {
    "column-gap": "1.5rem"
  },
  ".column-gap-6\\!": {
    "column-gap": "1.5rem !important"
  },
  ".column-gap-7": {
    "column-gap": "2rem"
  },
  ".column-gap-7\\!": {
    "column-gap": "2rem !important"
  },
  ".row-gap-1": {
    "row-gap": "0.125rem"
  },
  ".row-gap-1\\!": {
    "row-gap": "0.125rem !important"
  },
  ".row-gap-2": {
    "row-gap": "0.25rem"
  },
  ".row-gap-2\\!": {
    "row-gap": "0.25rem !important"
  },
  ".row-gap-3": {
    "row-gap": "0.5rem"
  },
  ".row-gap-3\\!": {
    "row-gap": "0.5rem !important"
  },
  ".row-gap-4": {
    "row-gap": "0.75rem"
  },
  ".row-gap-4\\!": {
    "row-gap": "0.75rem !important"
  },
  ".row-gap-5": {
    "row-gap": "1rem"
  },
  ".row-gap-5\\!": {
    "row-gap": "1rem !important"
  },
  ".row-gap-6": {
    "row-gap": "1.5rem"
  },
  ".row-gap-6\\!": {
    "row-gap": "1.5rem !important"
  },
  ".row-gap-7": {
    "row-gap": "2rem"
  },
  ".row-gap-7\\!": {
    "row-gap": "2rem !important"
  },
  ".sm-ml-3": {
    "@media (min-width: 576px)": {
      "margin-left": "0.5rem"
    }
  },
  ".sm-ml-3\\!": {
    "@media (min-width: 576px)": {
      "margin-left": "0.5rem !important"
    }
  },
  ".sm-ml-5": {
    "@media (min-width: 576px)": {
      "margin-left": "1rem"
    }
  },
  ".sm-ml-5\\!": {
    "@media (min-width: 576px)": {
      "margin-left": "1rem !important"
    }
  },
  ".sm-ml-7": {
    "@media (min-width: 576px)": {
      "margin-left": "2rem"
    }
  },
  ".sm-ml-7\\!": {
    "@media (min-width: 576px)": {
      "margin-left": "2rem !important"
    }
  },
  ".sm-mr-0": {
    "@media (min-width: 576px)": {
      "margin-right": "0"
    }
  },
  ".sm-mr-0\\!": {
    "@media (min-width: 576px)": {
      "margin-right": "0 !important"
    }
  },
  ".sm-mt-0": {
    "@media (min-width: 576px)": {
      "margin-top": "0"
    }
  },
  ".sm-mt-0\\!": {
    "@media (min-width: 576px)": {
      "margin-top": "0 !important"
    }
  },
  ".sm-mt-5": {
    "@media (min-width: 576px)": {
      "margin-top": "1rem"
    }
  },
  ".sm-mt-5\\!": {
    "@media (min-width: 576px)": {
      "margin-top": "1rem !important"
    }
  },
  ".sm-mt-6": {
    "@media (min-width: 576px)": {
      "margin-top": "1.5rem"
    }
  },
  ".sm-mt-6\\!": {
    "@media (min-width: 576px)": {
      "margin-top": "1.5rem !important"
    }
  },
  ".sm-mb-0": {
    "@media (min-width: 576px)": {
      "margin-bottom": "0"
    }
  },
  ".sm-mb-0\\!": {
    "@media (min-width: 576px)": {
      "margin-bottom": "0 !important"
    }
  },
  ".sm-mb-7": {
    "@media (min-width: 576px)": {
      "margin-bottom": "2rem"
    }
  },
  ".sm-mb-7\\!": {
    "@media (min-width: 576px)": {
      "margin-bottom": "2rem !important"
    }
  },
  ".sm-my-12": {
    "@media (min-width: 576px)": {
      "margin-top": "5rem",
      "margin-bottom": "5rem"
    }
  },
  ".sm-my-12\\!": {
    "@media (min-width: 576px)": {
      "margin-top": "5rem !important",
      "margin-bottom": "5rem !important"
    }
  },
  ".sm-mx-0": {
    "@media (min-width: 576px)": {
      "margin-left": "0",
      "margin-right": "0"
    }
  },
  ".sm-mx-0\\!": {
    "@media (min-width: 576px)": {
      "margin-left": "0 !important",
      "margin-right": "0 !important"
    }
  },
  ".md-mt-0": {
    "@media (min-width: 768px)": {
      "margin-top": "0"
    }
  },
  ".md-mt-0\\!": {
    "@media (min-width: 768px)": {
      "margin-top": "0 !important"
    }
  },
  ".md-mt-5": {
    "@media (min-width: 768px)": {
      "margin-top": "1rem"
    }
  },
  ".md-mt-5\\!": {
    "@media (min-width: 768px)": {
      "margin-top": "1rem !important"
    }
  },
  ".md-mb-0": {
    "@media (min-width: 768px)": {
      "margin-bottom": "0"
    }
  },
  ".md-mb-0\\!": {
    "@media (min-width: 768px)": {
      "margin-bottom": "0 !important"
    }
  },
  ".md-mb-3": {
    "@media (min-width: 768px)": {
      "margin-bottom": "0.5rem"
    }
  },
  ".md-mb-3\\!": {
    "@media (min-width: 768px)": {
      "margin-bottom": "0.5rem !important"
    }
  },
  ".md-mb-6": {
    "@media (min-width: 768px)": {
      "margin-bottom": "1.5rem"
    }
  },
  ".md-mb-6\\!": {
    "@media (min-width: 768px)": {
      "margin-bottom": "1.5rem !important"
    }
  },
  ".md-mb-12": {
    "@media (min-width: 768px)": {
      "margin-bottom": "5rem"
    }
  },
  ".md-mb-12\\!": {
    "@media (min-width: 768px)": {
      "margin-bottom": "5rem !important"
    }
  },
  ".lg-mb-0": {
    "@media (min-width: 992px)": {
      "margin-bottom": "0"
    }
  },
  ".lg-mb-0\\!": {
    "@media (min-width: 992px)": {
      "margin-bottom": "0 !important"
    }
  },
  ".lg-mb-5": {
    "@media (min-width: 992px)": {
      "margin-bottom": "1rem"
    }
  },
  ".lg-mb-5\\!": {
    "@media (min-width: 992px)": {
      "margin-bottom": "1rem !important"
    }
  },
  ".md-ml-auto": {
    "@media (min-width: 768px)": {
      "margin-left": "auto"
    }
  },
  ".md-ml-auto\\!": {
    "@media (min-width: 768px)": {
      "margin-left": "auto !important"
    }
  },
  ".md-ml-2": {
    "@media (min-width: 768px)": {
      "margin-left": "0.25rem"
    }
  },
  ".md-ml-2\\!": {
    "@media (min-width: 768px)": {
      "margin-left": "0.25rem !important"
    }
  },
  ".md-ml-3": {
    "@media (min-width: 768px)": {
      "margin-left": "0.5rem"
    }
  },
  ".md-ml-3\\!": {
    "@media (min-width: 768px)": {
      "margin-left": "0.5rem !important"
    }
  },
  ".md-mr-0": {
    "@media (min-width: 768px)": {
      "margin-right": "0"
    }
  },
  ".md-mr-0\\!": {
    "@media (min-width: 768px)": {
      "margin-right": "0 !important"
    }
  },
  ".md-mr-3": {
    "@media (min-width: 768px)": {
      "margin-right": "0.5rem"
    }
  },
  ".md-mr-3\\!": {
    "@media (min-width: 768px)": {
      "margin-right": "0.5rem !important"
    }
  },
  ".md-mr-5": {
    "@media (min-width: 768px)": {
      "margin-right": "1rem"
    }
  },
  ".md-mr-5\\!": {
    "@media (min-width: 768px)": {
      "margin-right": "1rem !important"
    }
  },
  ".lg-mr-2": {
    "@media (min-width: 992px)": {
      "margin-right": "0.25rem"
    }
  },
  ".lg-mr-2\\!": {
    "@media (min-width: 992px)": {
      "margin-right": "0.25rem !important"
    }
  },
  ".lg-mr-3": {
    "@media (min-width: 992px)": {
      "margin-right": "0.5rem"
    }
  },
  ".lg-mr-3\\!": {
    "@media (min-width: 992px)": {
      "margin-right": "0.5rem !important"
    }
  },
  ".lg-mr-10": {
    "@media (min-width: 992px)": {
      "margin-right": "3.5rem"
    }
  },
  ".lg-mr-10\\!": {
    "@media (min-width: 992px)": {
      "margin-right": "3.5rem !important"
    }
  },
  ".lg-mr-12": {
    "@media (min-width: 992px)": {
      "margin-right": "5rem"
    }
  },
  ".lg-mr-12\\!": {
    "@media (min-width: 992px)": {
      "margin-right": "5rem !important"
    }
  },
  ".lg-ml-2": {
    "@media (min-width: 992px)": {
      "margin-left": "0.25rem"
    }
  },
  ".lg-ml-2\\!": {
    "@media (min-width: 992px)": {
      "margin-left": "0.25rem !important"
    }
  },
  ".lg-ml-3": {
    "@media (min-width: 992px)": {
      "margin-left": "0.5rem"
    }
  },
  ".lg-ml-3\\!": {
    "@media (min-width: 992px)": {
      "margin-left": "0.5rem !important"
    }
  },
  ".lg-ml-10": {
    "@media (min-width: 992px)": {
      "margin-left": "3.5rem"
    }
  },
  ".lg-ml-10\\!": {
    "@media (min-width: 992px)": {
      "margin-left": "3.5rem !important"
    }
  },
  ".lg-ml-12": {
    "@media (min-width: 992px)": {
      "margin-left": "5rem"
    }
  },
  ".lg-ml-12\\!": {
    "@media (min-width: 992px)": {
      "margin-left": "5rem !important"
    }
  },
  ".xl-ml-3": {
    "@media (min-width: 1200px)": {
      "margin-left": "0.5rem"
    }
  },
  ".xl-ml-3\\!": {
    "@media (min-width: 1200px)": {
      "margin-left": "0.5rem !important"
    }
  },
  ".lg-mx-2": {
    "@media (min-width: 992px)": {
      "margin-left": "0.25rem",
      "margin-right": "0.25rem"
    }
  },
  ".lg-mx-2\\!": {
    "@media (min-width: 992px)": {
      "margin-left": "0.25rem !important",
      "margin-right": "0.25rem !important"
    }
  },
  ".lg-mx-3": {
    "@media (min-width: 992px)": {
      "margin-left": "0.5rem",
      "margin-right": "0.5rem"
    }
  },
  ".lg-mx-3\\!": {
    "@media (min-width: 992px)": {
      "margin-left": "0.5rem !important",
      "margin-right": "0.5rem !important"
    }
  },
  ".lg-mx-12": {
    "@media (min-width: 992px)": {
      "margin-left": "5rem",
      "margin-right": "5rem"
    }
  },
  ".lg-mx-12\\!": {
    "@media (min-width: 992px)": {
      "margin-left": "5rem !important",
      "margin-right": "5rem !important"
    }
  },
  ".lg-my-5": {
    "@media (min-width: 992px)": {
      "margin-top": "1rem",
      "margin-bottom": "1rem"
    }
  },
  ".lg-my-5\\!": {
    "@media (min-width: 992px)": {
      "margin-top": "1rem !important",
      "margin-bottom": "1rem !important"
    }
  },
  ".lg-mt-0": {
    "@media (min-width: 992px)": {
      "margin-top": "0"
    }
  },
  ".lg-mt-0\\!": {
    "@media (min-width: 992px)": {
      "margin-top": "0 !important"
    }
  },
  ".lg-mt-5": {
    "@media (min-width: 992px)": {
      "margin-top": "1rem"
    }
  },
  ".lg-mt-5\\!": {
    "@media (min-width: 992px)": {
      "margin-top": "1rem !important"
    }
  },
  ".sm-pr-2": {
    "@media (min-width: 576px)": {
      "padding-right": "0.25rem"
    }
  },
  ".sm-pr-2\\!": {
    "@media (min-width: 576px)": {
      "padding-right": "0.25rem !important"
    }
  },
  ".sm-pr-4": {
    "@media (min-width: 576px)": {
      "padding-right": "0.75rem"
    }
  },
  ".sm-pr-4\\!": {
    "@media (min-width: 576px)": {
      "padding-right": "0.75rem !important"
    }
  },
  ".sm-pl-0": {
    "@media (min-width: 576px)": {
      "padding-left": "0"
    }
  },
  ".sm-pl-0\\!": {
    "@media (min-width: 576px)": {
      "padding-left": "0 !important"
    }
  },
  ".sm-pl-6": {
    "@media (min-width: 576px)": {
      "padding-left": "1.5rem"
    }
  },
  ".sm-pl-6\\!": {
    "@media (min-width: 576px)": {
      "padding-left": "1.5rem !important"
    }
  },
  ".md-pt-0": {
    "@media (min-width: 768px)": {
      "padding-top": "0"
    }
  },
  ".md-pt-0\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "0 !important"
    }
  },
  ".md-pt-1": {
    "@media (min-width: 768px)": {
      "padding-top": "0.125rem"
    }
  },
  ".md-pt-1\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "0.125rem !important"
    }
  },
  ".md-pt-2": {
    "@media (min-width: 768px)": {
      "padding-top": "0.25rem"
    }
  },
  ".md-pt-2\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "0.25rem !important"
    }
  },
  ".md-pt-3": {
    "@media (min-width: 768px)": {
      "padding-top": "0.5rem"
    }
  },
  ".md-pt-3\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "0.5rem !important"
    }
  },
  ".md-pt-4": {
    "@media (min-width: 768px)": {
      "padding-top": "0.75rem"
    }
  },
  ".md-pt-4\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "0.75rem !important"
    }
  },
  ".md-pt-5": {
    "@media (min-width: 768px)": {
      "padding-top": "1rem"
    }
  },
  ".md-pt-5\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "1rem !important"
    }
  },
  ".md-pt-11": {
    "@media (min-width: 768px)": {
      "padding-top": "4rem"
    }
  },
  ".md-pt-11\\!": {
    "@media (min-width: 768px)": {
      "padding-top": "4rem !important"
    }
  },
  ".md-pr-0": {
    "@media (min-width: 768px)": {
      "padding-right": "0"
    }
  },
  ".md-pr-0\\!": {
    "@media (min-width: 768px)": {
      "padding-right": "0 !important"
    }
  },
  ".md-pr-1": {
    "@media (min-width: 768px)": {
      "padding-right": "0.125rem"
    }
  },
  ".md-pr-1\\!": {
    "@media (min-width: 768px)": {
      "padding-right": "0.125rem !important"
    }
  },
  ".md-pr-3": {
    "@media (min-width: 768px)": {
      "padding-right": "0.5rem"
    }
  },
  ".md-pr-3\\!": {
    "@media (min-width: 768px)": {
      "padding-right": "0.5rem !important"
    }
  },
  ".md-pr-4": {
    "@media (min-width: 768px)": {
      "padding-right": "0.75rem"
    }
  },
  ".md-pr-4\\!": {
    "@media (min-width: 768px)": {
      "padding-right": "0.75rem !important"
    }
  },
  ".md-pr-5": {
    "@media (min-width: 768px)": {
      "padding-right": "1rem"
    }
  },
  ".md-pr-5\\!": {
    "@media (min-width: 768px)": {
      "padding-right": "1rem !important"
    }
  },
  ".md-pb-0": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0"
    }
  },
  ".md-pb-0\\!": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0 !important"
    }
  },
  ".md-pb-1": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.125rem"
    }
  },
  ".md-pb-1\\!": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.125rem !important"
    }
  },
  ".md-pb-2": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.25rem"
    }
  },
  ".md-pb-2\\!": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.25rem !important"
    }
  },
  ".md-pb-3": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.5rem"
    }
  },
  ".md-pb-3\\!": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.5rem !important"
    }
  },
  ".md-pb-4": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.75rem"
    }
  },
  ".md-pb-4\\!": {
    "@media (min-width: 768px)": {
      "padding-bottom": "0.75rem !important"
    }
  },
  ".md-pb-5": {
    "@media (min-width: 768px)": {
      "padding-bottom": "1rem"
    }
  },
  ".md-pb-5\\!": {
    "@media (min-width: 768px)": {
      "padding-bottom": "1rem !important"
    }
  },
  ".md-pl-0": {
    "@media (min-width: 768px)": {
      "padding-left": "0"
    }
  },
  ".md-pl-0\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "0 !important"
    }
  },
  ".md-pl-1": {
    "@media (min-width: 768px)": {
      "padding-left": "0.125rem"
    }
  },
  ".md-pl-1\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "0.125rem !important"
    }
  },
  ".md-pl-2": {
    "@media (min-width: 768px)": {
      "padding-left": "0.25rem"
    }
  },
  ".md-pl-2\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "0.25rem !important"
    }
  },
  ".md-pl-3": {
    "@media (min-width: 768px)": {
      "padding-left": "0.5rem"
    }
  },
  ".md-pl-3\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "0.5rem !important"
    }
  },
  ".md-pl-4": {
    "@media (min-width: 768px)": {
      "padding-left": "0.75rem"
    }
  },
  ".md-pl-4\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "0.75rem !important"
    }
  },
  ".md-pl-5": {
    "@media (min-width: 768px)": {
      "padding-left": "1rem"
    }
  },
  ".md-pl-5\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "1rem !important"
    }
  },
  ".md-pl-7": {
    "@media (min-width: 768px)": {
      "padding-left": "2rem"
    }
  },
  ".md-pl-7\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "2rem !important"
    }
  },
  ".md-px-7": {
    "@media (min-width: 768px)": {
      "padding-left": "2rem",
      "padding-right": "2rem"
    }
  },
  ".md-px-7\\!": {
    "@media (min-width: 768px)": {
      "padding-left": "2rem !important",
      "padding-right": "2rem !important"
    }
  },
  ".lg-pt-0": {
    "@media (min-width: 992px)": {
      "padding-top": "0"
    }
  },
  ".lg-pt-0\\!": {
    "@media (min-width: 992px)": {
      "padding-top": "0 !important"
    }
  },
  ".lg-pt-1": {
    "@media (min-width: 992px)": {
      "padding-top": "0.125rem"
    }
  },
  ".lg-pt-1\\!": {
    "@media (min-width: 992px)": {
      "padding-top": "0.125rem !important"
    }
  },
  ".lg-pt-2": {
    "@media (min-width: 992px)": {
      "padding-top": "0.25rem"
    }
  },
  ".lg-pt-2\\!": {
    "@media (min-width: 992px)": {
      "padding-top": "0.25rem !important"
    }
  },
  ".lg-pt-3": {
    "@media (min-width: 992px)": {
      "padding-top": "0.5rem"
    }
  },
  ".lg-pt-3\\!": {
    "@media (min-width: 992px)": {
      "padding-top": "0.5rem !important"
    }
  },
  ".lg-pt-4": {
    "@media (min-width: 992px)": {
      "padding-top": "0.75rem"
    }
  },
  ".lg-pt-4\\!": {
    "@media (min-width: 992px)": {
      "padding-top": "0.75rem !important"
    }
  },
  ".lg-pt-5": {
    "@media (min-width: 992px)": {
      "padding-top": "1rem"
    }
  },
  ".lg-pt-5\\!": {
    "@media (min-width: 992px)": {
      "padding-top": "1rem !important"
    }
  },
  ".lg-pr-0": {
    "@media (min-width: 992px)": {
      "padding-right": "0"
    }
  },
  ".lg-pr-0\\!": {
    "@media (min-width: 992px)": {
      "padding-right": "0 !important"
    }
  },
  ".lg-pr-1": {
    "@media (min-width: 992px)": {
      "padding-right": "0.125rem"
    }
  },
  ".lg-pr-1\\!": {
    "@media (min-width: 992px)": {
      "padding-right": "0.125rem !important"
    }
  },
  ".lg-pr-2": {
    "@media (min-width: 992px)": {
      "padding-right": "0.25rem"
    }
  },
  ".lg-pr-2\\!": {
    "@media (min-width: 992px)": {
      "padding-right": "0.25rem !important"
    }
  },
  ".lg-pr-3": {
    "@media (min-width: 992px)": {
      "padding-right": "0.5rem"
    }
  },
  ".lg-pr-3\\!": {
    "@media (min-width: 992px)": {
      "padding-right": "0.5rem !important"
    }
  },
  ".lg-pr-4": {
    "@media (min-width: 992px)": {
      "padding-right": "0.75rem"
    }
  },
  ".lg-pr-4\\!": {
    "@media (min-width: 992px)": {
      "padding-right": "0.75rem !important"
    }
  },
  ".lg-pr-5": {
    "@media (min-width: 992px)": {
      "padding-right": "1rem"
    }
  },
  ".lg-pr-5\\!": {
    "@media (min-width: 992px)": {
      "padding-right": "1rem !important"
    }
  },
  ".lg-pb-0": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0"
    }
  },
  ".lg-pb-0\\!": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0 !important"
    }
  },
  ".lg-pb-1": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.125rem"
    }
  },
  ".lg-pb-1\\!": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.125rem !important"
    }
  },
  ".lg-pb-2": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.25rem"
    }
  },
  ".lg-pb-2\\!": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.25rem !important"
    }
  },
  ".lg-pb-3": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.5rem"
    }
  },
  ".lg-pb-3\\!": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.5rem !important"
    }
  },
  ".lg-pb-4": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.75rem"
    }
  },
  ".lg-pb-4\\!": {
    "@media (min-width: 992px)": {
      "padding-bottom": "0.75rem !important"
    }
  },
  ".lg-pb-5": {
    "@media (min-width: 992px)": {
      "padding-bottom": "1rem"
    }
  },
  ".lg-pb-5\\!": {
    "@media (min-width: 992px)": {
      "padding-bottom": "1rem !important"
    }
  },
  ".lg-pl-0": {
    "@media (min-width: 992px)": {
      "padding-left": "0"
    }
  },
  ".lg-pl-0\\!": {
    "@media (min-width: 992px)": {
      "padding-left": "0 !important"
    }
  },
  ".lg-pl-1": {
    "@media (min-width: 992px)": {
      "padding-left": "0.125rem"
    }
  },
  ".lg-pl-1\\!": {
    "@media (min-width: 992px)": {
      "padding-left": "0.125rem !important"
    }
  },
  ".lg-pl-2": {
    "@media (min-width: 992px)": {
      "padding-left": "0.25rem"
    }
  },
  ".lg-pl-2\\!": {
    "@media (min-width: 992px)": {
      "padding-left": "0.25rem !important"
    }
  },
  ".lg-pl-3": {
    "@media (min-width: 992px)": {
      "padding-left": "0.5rem"
    }
  },
  ".lg-pl-3\\!": {
    "@media (min-width: 992px)": {
      "padding-left": "0.5rem !important"
    }
  },
  ".lg-pl-4": {
    "@media (min-width: 992px)": {
      "padding-left": "0.75rem"
    }
  },
  ".lg-pl-4\\!": {
    "@media (min-width: 992px)": {
      "padding-left": "0.75rem !important"
    }
  },
  ".lg-pl-5": {
    "@media (min-width: 992px)": {
      "padding-left": "1rem"
    }
  },
  ".lg-pl-5\\!": {
    "@media (min-width: 992px)": {
      "padding-left": "1rem !important"
    }
  },
  ".collapse-empty": {
    "&:empty": {
      "padding": "0",
      "margin": "0"
    }
  },
  ".collapse-empty\\!": {
    "&:empty": {
      "padding": "0 !important",
      "margin": "0 !important"
    }
  },
  ".fill-current-color": {
    "fill": "currentColor"
  },
  ".fill-current-color\\!": {
    "fill": "currentColor !important"
  },
  ".fill-blue-200\\!": {
    "fill": "var(--blue-200, #9dc7f1) !important"
  },
  ".fill-blue-500\\!": {
    "fill": "var(--blue-500, #1f75cb) !important"
  },
  ".stop-color-gray-50": {
    "stop-color": "var(--gray-50, #ececef)"
  },
  ".stop-color-gray-50\\!": {
    "stop-color": "var(--gray-50, #ececef) !important"
  },
  ".stop-color-gray-100": {
    "stop-color": "var(--gray-100, #dcdcde)"
  },
  ".stop-color-gray-100\\!": {
    "stop-color": "var(--gray-100, #dcdcde) !important"
  },
  ".stop-color-gray-200": {
    "stop-color": "var(--gray-200, #bfbfc3)"
  },
  ".stop-color-gray-200\\!": {
    "stop-color": "var(--gray-200, #bfbfc3) !important"
  },
  ".stroke-white\\!": {
    "stroke": "var(--white, #fff) !important"
  },
  ".stroke-gray-200\\!": {
    "stroke": "var(--gray-200, #bfbfc3) !important"
  },
  ".stroke-blue-400\\!": {
    "stroke": "var(--blue-400, #428fdc) !important"
  },
  ".stroke-trans": {
    "stroke": "transparent"
  },
  ".stroke-trans\\!": {
    "stroke": "transparent !important"
  },
  ".fill-gray-100\\!": {
    "fill": "var(--gray-100, #dcdcde) !important"
  },
  ".fill-gray-200\\!": {
    "fill": "var(--gray-200, #bfbfc3) !important"
  },
  ".fill-gray-400\\!": {
    "fill": "var(--gray-400, #89888d) !important"
  },
  ".fill-gray-600\\!": {
    "fill": "var(--gray-600, #626168) !important"
  },
  ".fill-gray-700\\!": {
    "fill": "var(--gray-700, #535158) !important"
  },
  ".fill-green-500\\!": {
    "fill": "var(--green-500, #108548) !important"
  },
  ".fill-green-700\\!": {
    "fill": "var(--green-700, #24663b) !important"
  },
  ".fill-transparent": {
    "fill": "transparent"
  },
  ".fill-transparent\\!": {
    "fill": "transparent !important"
  },
  ".text-left\\!": {
    "text-align": "left !important"
  },
  ".text-center\\!": {
    "text-align": "center !important"
  },
  ".text-right\\!": {
    "text-align": "right !important"
  },
  ".reset-text-align": {
    "text-align": "inherit"
  },
  ".reset-text-align\\!": {
    "text-align": "inherit !important"
  },
  ".text-decoration-none": {
    "text-decoration": "none"
  },
  ".active-text-decoration-none": {
    "&:active": {
      "text-decoration": "none"
    }
  },
  ".focus-text-decoration-none": {
    "&:focus": {
      "text-decoration": "none"
    }
  },
  ".hover-text-decoration-none": {
    "&:hover": {
      "text-decoration": "none"
    }
  },
  ".text-decoration-none\\!": {
    "text-decoration": "none !important"
  },
  ".active-text-decoration-none\\!": {
    "&:active": {
      "text-decoration": "none !important"
    }
  },
  ".focus-text-decoration-none\\!": {
    "&:focus": {
      "text-decoration": "none !important"
    }
  },
  ".hover-text-decoration-none\\!": {
    "&:hover": {
      "text-decoration": "none !important"
    }
  },
  ".text-decoration-underline": {
    "text-decoration": "underline"
  },
  ".active-text-decoration-underline": {
    "&:active": {
      "text-decoration": "underline"
    }
  },
  ".focus-text-decoration-underline": {
    "&:focus": {
      "text-decoration": "underline"
    }
  },
  ".hover-text-decoration-underline": {
    "&:hover": {
      "text-decoration": "underline"
    }
  },
  ".text-decoration-underline\\!": {
    "text-decoration": "underline !important"
  },
  ".active-text-decoration-underline\\!": {
    "&:active": {
      "text-decoration": "underline !important"
    }
  },
  ".focus-text-decoration-underline\\!": {
    "&:focus": {
      "text-decoration": "underline !important"
    }
  },
  ".hover-text-decoration-underline\\!": {
    "&:hover": {
      "text-decoration": "underline !important"
    }
  },
  ".reset-text-decoration-color": {
    "text-decoration-color": "inherit"
  },
  ".reset-text-decoration-color\\!": {
    "text-decoration-color": "inherit !important"
  },
  ".text-decoration-color-gray-500": {
    "text-decoration-color": "var(--gray-500, #737278)"
  },
  ".text-decoration-color-gray-500\\!": {
    "text-decoration-color": "var(--gray-500, #737278) !important"
  },
  ".text-decoration-color-gray-700": {
    "text-decoration-color": "var(--gray-700, #535158)"
  },
  ".text-decoration-color-gray-700\\!": {
    "text-decoration-color": "var(--gray-700, #535158) !important"
  },
  ".text-decoration-color-gray-900": {
    "text-decoration-color": "var(--gray-900, #333238)"
  },
  ".text-decoration-color-gray-900\\!": {
    "text-decoration-color": "var(--gray-900, #333238) !important"
  },
  ".text-transform-none": {
    "text-transform": "none"
  },
  ".text-transform-none\\!": {
    "text-transform": "none !important"
  },
  ".text-transform-capitalize": {
    "text-transform": "capitalize"
  },
  ".text-transform-capitalize\\!": {
    "text-transform": "capitalize !important"
  },
  ".text-transform-uppercase": {
    "text-transform": "uppercase"
  },
  ".text-transform-uppercase\\!": {
    "text-transform": "uppercase !important"
  },
  ".text-overflow-ellipsis": {
    "text-overflow": "ellipsis"
  },
  ".text-overflow-ellipsis\\!": {
    "text-overflow": "ellipsis !important"
  },
  ".line-clamp-1": {
    "white-space": "normal",
    "-webkit-line-clamp": "1",
    "-webkit-box-orient": "vertical",
    "display": "-webkit-box",
    "overflow": "hidden"
  },
  ".line-clamp-1\\!": {
    "white-space": "normal !important",
    "-webkit-line-clamp": "1 !important",
    "-webkit-box-orient": "vertical !important",
    "display": "-webkit-box !important",
    "overflow": "hidden !important"
  },
  ".line-clamp-2": {
    "white-space": "normal",
    "-webkit-line-clamp": "2",
    "-webkit-box-orient": "vertical",
    "display": "-webkit-box",
    "overflow": "hidden"
  },
  ".line-clamp-2\\!": {
    "white-space": "normal !important",
    "-webkit-line-clamp": "2 !important",
    "-webkit-box-orient": "vertical !important",
    "display": "-webkit-box !important",
    "overflow": "hidden !important"
  },
  ".line-clamp-3": {
    "white-space": "normal",
    "-webkit-line-clamp": "3",
    "-webkit-box-orient": "vertical",
    "display": "-webkit-box",
    "overflow": "hidden"
  },
  ".line-clamp-3\\!": {
    "white-space": "normal !important",
    "-webkit-line-clamp": "3 !important",
    "-webkit-box-orient": "vertical !important",
    "display": "-webkit-box !important",
    "overflow": "hidden !important"
  },
  ".text-indent-0": {
    "text-indent": "0"
  },
  ".text-indent-0\\!": {
    "text-indent": "0 !important"
  },
  ".text-indent-hide": {
    "text-indent": "-9999px"
  },
  ".text-indent-hide\\!": {
    "text-indent": "-9999px !important"
  },
  ".white-space-normal": {
    "white-space": "normal"
  },
  ".white-space-normal\\!": {
    "white-space": "normal !important"
  },
  ".white-space-nowrap": {
    "white-space": "nowrap"
  },
  ".white-space-nowrap\\!": {
    "white-space": "nowrap !important"
  },
  ".white-space-pre-wrap": {
    "white-space": "pre-wrap"
  },
  ".white-space-pre-wrap\\!": {
    "white-space": "pre-wrap !important"
  },
  ".white-space-pre-line": {
    "white-space": "pre-line"
  },
  ".white-space-pre-line\\!": {
    "white-space": "pre-line !important"
  },
  ".md-white-space-nowrap": {
    "@media (min-width: 768px)": {
      "white-space": "nowrap"
    }
  },
  ".md-white-space-nowrap\\!": {
    "@media (min-width: 768px)": {
      "white-space": "nowrap !important"
    }
  },
  ".word-break-all": {
    "word-break": "break-all"
  },
  ".word-break-all\\!": {
    "word-break": "break-all !important"
  },
  ".word-break-word": {
    "word-break": "break-word"
  },
  ".word-break-word\\!": {
    "word-break": "break-word !important"
  },
  ".overflow-break-word": {
    "overflow-wrap": "break-word",
    "hyphens": "auto"
  },
  ".overflow-break-word\\!": {
    "overflow-wrap": "break-word !important",
    "hyphens": "auto !important"
  },
  ".overflow-anywhere": {
    "hyphens": "auto",
    "overflow-wrap": "anywhere",
    "word-break": "normal"
  },
  ".overflow-anywhere\\!": {
    "hyphens": "auto !important",
    "overflow-wrap": "anywhere !important",
    "word-break": "normal !important"
  },
  ".str-truncated": {
    "display": "inline-block",
    "overflow": "hidden",
    "text-overflow": "ellipsis",
    "vertical-align": "top",
    "white-space": "nowrap",
    "max-width": "82%"
  },
  ".str-truncated\\!": {
    "display": "inline-block !important",
    "overflow": "hidden !important",
    "text-overflow": "ellipsis !important",
    "vertical-align": "top !important",
    "white-space": "nowrap !important",
    "max-width": "82% !important"
  },
  ".text-truncate": {
    "overflow": "hidden",
    "text-overflow": "ellipsis",
    "white-space": "nowrap"
  },
  ".text-truncate\\!": {
    "overflow": "hidden !important",
    "text-overflow": "ellipsis !important",
    "white-space": "nowrap !important"
  },
  ".translate-x-0\\!": {
    "transform": "translateX(0) !important"
  },
  ".translate-x-100": {
    "transform": "translateX(100%)"
  },
  ".translate-x-100\\!": {
    "transform": "translateX(100%) !important"
  },
  ".translate-x-n50": {
    "transform": "translateX(-50%)"
  },
  ".translate-x-n50\\!": {
    "transform": "translateX(-50%) !important"
  },
  ".translate-y-0\\!": {
    "transform": "translateY(0) !important"
  },
  ".translate-y-100": {
    "transform": "translateY(100%)"
  },
  ".translate-y-100\\!": {
    "transform": "translateY(100%) !important"
  },
  ".translate-y-n50": {
    "transform": "translateY(-50%)"
  },
  ".translate-y-n50\\!": {
    "transform": "translateY(-50%) !important"
  },
  ".translate-y-n100": {
    "transform": "translateY(-100%)"
  },
  ".translate-y-n100\\!": {
    "transform": "translateY(-100%) !important"
  },
  ".rotate-90\\!": {
    "transform": "rotate(90deg) !important"
  },
  ".rotate-180\\!": {
    "transform": "rotate(180deg) !important"
  },
  ".rotate-270": {
    "transform": "rotate(270deg)"
  },
  ".rotate-270\\!": {
    "transform": "rotate(270deg) !important"
  },
  ".flip-horizontal": {
    "transform": "scale(-1, 1)"
  },
  ".flip-horizontal\\!": {
    "transform": "scale(-1, 1) !important"
  },
  ".flip-vertical": {
    "transform": "scale(1, -1)"
  },
  ".flip-vertical\\!": {
    "transform": "scale(1, -1) !important"
  },
  ".flip-both": {
    "transform": "scale(-1, -1)"
  },
  ".flip-both\\!": {
    "transform": "scale(-1, -1) !important"
  },
  ".transition-property-border-color": {
    "transition-property": "border-color"
  },
  ".transition-property-border-color\\!": {
    "transition-property": "border-color !important"
  },
  ".transition-property-width": {
    "transition-property": "width"
  },
  ".transition-property-width\\!": {
    "transition-property": "width !important"
  },
  ".transition-property-stroke": {
    "transition-property": "stroke"
  },
  ".transition-property-stroke\\!": {
    "transition-property": "stroke !important"
  },
  ".transition-property-stroke-opacity": {
    "transition-property": "stroke-opacity"
  },
  ".transition-property-stroke-opacity\\!": {
    "transition-property": "stroke-opacity !important"
  },
  ".transition-duration-slow": {
    "transition-duration": "0.4s"
  },
  ".transition-duration-slow\\!": {
    "transition-duration": "0.4s !important"
  },
  ".transition-duration-medium": {
    "transition-duration": "0.2s"
  },
  ".transition-duration-medium\\!": {
    "transition-duration": "0.2s !important"
  },
  ".transition-duration-fast": {
    "transition-duration": "0.1s"
  },
  ".transition-duration-fast\\!": {
    "transition-duration": "0.1s !important"
  },
  ".transition-timing-function-ease": {
    "transition-timing-function": "ease"
  },
  ".transition-timing-function-ease\\!": {
    "transition-timing-function": "ease !important"
  },
  ".transition-slow": {
    "transition": "all 0.4s ease"
  },
  ".transition-slow\\!": {
    "transition": "all 0.4s ease !important"
  },
  ".transition-medium": {
    "transition": "all 0.2s ease"
  },
  ".transition-medium\\!": {
    "transition": "all 0.2s ease !important"
  },
  ".font-monospace": {
    "font-family": "var(--default-mono-font, \"GitLab Mono\"), \"JetBrains Mono\", \"Menlo\", \"DejaVu Sans Mono\", \"Liberation Mono\", \"Consolas\", \"Ubuntu Mono\", \"Courier New\", \"andale mono\", \"lucida console\", monospace",
    "font-variant-ligatures": "none"
  },
  ".font-monospace\\!": {
    "font-family": "var(--default-mono-font, \"GitLab Mono\"), \"JetBrains Mono\", \"Menlo\", \"DejaVu Sans Mono\", \"Liberation Mono\", \"Consolas\", \"Ubuntu Mono\", \"Courier New\", \"andale mono\", \"lucida console\", monospace !important",
    "font-variant-ligatures": "none !important"
  },
  ".font-regular": {
    "font-family": "var(--default-regular-font, \"GitLab Sans\"), -apple-system, BlinkMacSystemFont, \"Segoe UI\", Roboto, \"Noto Sans\", Ubuntu, Cantarell, \"Helvetica Neue\", sans-serif, \"Apple Color Emoji\", \"Segoe UI Emoji\", \"Segoe UI Symbol\", \"Noto Color Emoji\""
  },
  ".font-regular\\!": {
    "font-family": "var(--default-regular-font, \"GitLab Sans\"), -apple-system, BlinkMacSystemFont, \"Segoe UI\", Roboto, \"Noto Sans\", Ubuntu, Cantarell, \"Helvetica Neue\", sans-serif, \"Apple Color Emoji\", \"Segoe UI Emoji\", \"Segoe UI Symbol\", \"Noto Color Emoji\" !important"
  },
  ".font-style-italic": {
    "font-style": "italic"
  },
  ".font-style-italic\\!": {
    "font-style": "italic !important"
  },
  ".font-style-normal": {
    "font-style": "normal"
  },
  ".font-style-normal\\!": {
    "font-style": "normal !important"
  },
  ".heading-6": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.8125rem",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-6\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.8125rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-6-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.8125rem",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-6-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.8125rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-5": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.875rem",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-5\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.875rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-5-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.875rem",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-5-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.875rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-4": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1rem",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-4\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-4-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1rem",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-4-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-3": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.125rem, 0.9027777778rem + 0.462962963vw, 1.25rem)",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-3\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.125rem, 0.9027777778rem + 0.462962963vw, 1.25rem) !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-3-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1.125rem",
    "letter-spacing": "inherit",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-3-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1.125rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-2": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.3125rem, 0.8680555556rem + 0.9259259259vw, 1.5625rem)",
    "letter-spacing": "-0.01em",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-2\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.3125rem, 0.8680555556rem + 0.9259259259vw, 1.5625rem) !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-2-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1.3125rem",
    "letter-spacing": "-0.01em",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-2-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1.3125rem !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-1": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.5rem, 0.8333333333rem + 1.3888888889vw, 1.875rem)",
    "letter-spacing": "-0.01em",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-1\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.5rem, 0.8333333333rem + 1.3888888889vw, 1.875rem) !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-1-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1.5rem",
    "letter-spacing": "-0.01em",
    "line-height": "1.25",
    "margin-bottom": "1rem"
  },
  ".heading-1-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1.5rem !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important",
    "margin-bottom": "1rem !important"
  },
  ".heading-display": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.75rem, 0.8611111111rem + 1.8518518519vw, 2.25rem)",
    "letter-spacing": "-0.01em",
    "line-height": "1.125",
    "margin-bottom": "1.5rem"
  },
  ".heading-display\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.75rem, 0.8611111111rem + 1.8518518519vw, 2.25rem) !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.125 !important",
    "margin-bottom": "1.5rem !important"
  },
  ".heading-scale-100": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.75rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-100\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.75rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-100-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.75rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-100-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.75rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-200": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.8125rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-200\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.8125rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-200-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.8125rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-200-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.8125rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-300": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.875rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-300\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.875rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-300-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "0.875rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-300-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "0.875rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-400": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-400\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-400-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-400-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-500": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.125rem, 0.9027777778rem + 0.462962963vw, 1.25rem)",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-500\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.125rem, 0.9027777778rem + 0.462962963vw, 1.25rem) !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-500-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1.125rem",
    "letter-spacing": "inherit",
    "line-height": "1.25"
  },
  ".heading-scale-500-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1.125rem !important",
    "letter-spacing": "inherit !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-600": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.3125rem, 0.8680555556rem + 0.9259259259vw, 1.5625rem)",
    "letter-spacing": "-0.01em",
    "line-height": "1.25"
  },
  ".heading-scale-600\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.3125rem, 0.8680555556rem + 0.9259259259vw, 1.5625rem) !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-600-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1.3125rem",
    "letter-spacing": "-0.01em",
    "line-height": "1.25"
  },
  ".heading-scale-600-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1.3125rem !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-700": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.5rem, 0.8333333333rem + 1.3888888889vw, 1.875rem)",
    "letter-spacing": "-0.01em",
    "line-height": "1.25"
  },
  ".heading-scale-700\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.5rem, 0.8333333333rem + 1.3888888889vw, 1.875rem) !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-700-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1.5rem",
    "letter-spacing": "-0.01em",
    "line-height": "1.25"
  },
  ".heading-scale-700-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1.5rem !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.25 !important"
  },
  ".heading-scale-800": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "clamp(1.75rem, 0.8611111111rem + 1.8518518519vw, 2.25rem)",
    "letter-spacing": "-0.01em",
    "line-height": "1.125"
  },
  ".heading-scale-800\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "clamp(1.75rem, 0.8611111111rem + 1.8518518519vw, 2.25rem) !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.125 !important"
  },
  ".heading-scale-800-fixed": {
    "font-weight": "600",
    "margin-top": "0",
    "font-size": "1.75rem",
    "letter-spacing": "-0.01em",
    "line-height": "1.125"
  },
  ".heading-scale-800-fixed\\!": {
    "font-weight": "600 !important",
    "margin-top": "0 !important",
    "font-size": "1.75rem !important",
    "letter-spacing": "-0.01em !important",
    "line-height": "1.125 !important"
  },
  ".font-xs": {
    "font-size": "0.625rem"
  },
  ".font-xs\\!": {
    "font-size": "0.625rem !important"
  },
  ".font-sm": {
    "font-size": "0.75rem"
  },
  ".font-sm\\!": {
    "font-size": "0.75rem !important"
  },
  ".font-base": {
    "font-size": "0.875rem"
  },
  ".font-base\\!": {
    "font-size": "0.875rem !important"
  },
  ".font-lg": {
    "font-size": "1rem"
  },
  ".font-lg\\!": {
    "font-size": "1rem !important"
  },
  ".font-size-h-display": {
    "font-size": "1.75rem"
  },
  ".font-size-h-display\\!": {
    "font-size": "1.75rem !important"
  },
  ".font-size-h1": {
    "font-size": "1.4375rem"
  },
  ".font-size-h1\\!": {
    "font-size": "1.4375rem !important"
  },
  ".font-size-h2": {
    "font-size": "1.1875rem"
  },
  ".font-size-h2\\!": {
    "font-size": "1.1875rem !important"
  },
  ".font-size-h-display-xl": {
    "font-size": "2.8125rem"
  },
  ".font-size-h-display-xl\\!": {
    "font-size": "2.8125rem !important"
  },
  ".font-size-h1-xl": {
    "font-size": "2rem"
  },
  ".font-size-h1-xl\\!": {
    "font-size": "2rem !important"
  },
  ".font-size-h2-xl": {
    "font-size": "1.4375rem"
  },
  ".font-size-h2-xl\\!": {
    "font-size": "1.4375rem !important"
  },
  ".font-icon-size": {
    "font-size": "1rem"
  },
  ".font-icon-size\\!": {
    "font-size": "1rem !important"
  },
  ".font-size-markdown-sm": {
    "font-size": "0.875rem"
  },
  ".font-size-markdown-sm\\!": {
    "font-size": "0.875rem !important"
  },
  ".font-size-markdown": {
    "font-size": "1rem"
  },
  ".font-size-markdown\\!": {
    "font-size": "1rem !important"
  },
  ".font-size-markdown-h1": {
    "font-size": "1.75rem"
  },
  ".font-size-markdown-h1\\!": {
    "font-size": "1.75rem !important"
  },
  ".font-size-markdown-h2": {
    "font-size": "1.4375rem"
  },
  ".font-size-markdown-h2\\!": {
    "font-size": "1.4375rem !important"
  },
  ".font-size-markdown-h3": {
    "font-size": "1.1875rem"
  },
  ".font-size-markdown-h3\\!": {
    "font-size": "1.1875rem !important"
  },
  ".font-size-compact-markdown-h1": {
    "font-size": "1.1875rem"
  },
  ".font-size-compact-markdown-h1\\!": {
    "font-size": "1.1875rem !important"
  },
  ".reset-font-size": {
    "font-size": "inherit"
  },
  ".reset-font-size\\!": {
    "font-size": "inherit !important"
  },
  ".font-weight-100": {
    "font-weight": "100"
  },
  ".font-weight-100\\!": {
    "font-weight": "100 !important"
  },
  ".font-weight-300": {
    "font-weight": "300"
  },
  ".font-weight-300\\!": {
    "font-weight": "300 !important"
  },
  ".font-weight-normal": {
    "font-weight": "400"
  },
  ".font-weight-normal\\!": {
    "font-weight": "400 !important"
  },
  ".font-weight-semibold": {
    "font-weight": "500"
  },
  ".font-weight-semibold\\!": {
    "font-weight": "500 !important"
  },
  ".font-weight-bold": {
    "font-weight": "600"
  },
  ".font-weight-bold\\!": {
    "font-weight": "600 !important"
  },
  ".sm-font-weight-bold": {
    "@media (min-width: 576px)": {
      "font-weight": "600"
    }
  },
  ".sm-font-weight-bold\\!": {
    "@media (min-width: 576px)": {
      "font-weight": "600 !important"
    }
  },
  ".line-height-0": {
    "line-height": "0"
  },
  ".line-height-0\\!": {
    "line-height": "0 !important"
  },
  ".line-height-1": {
    "line-height": "1"
  },
  ".line-height-1\\!": {
    "line-height": "1 !important"
  },
  ".line-height-ratio-0000": {
    "line-height": "0"
  },
  ".line-height-ratio-0000\\!": {
    "line-height": "0 !important"
  },
  ".line-height-ratio-1000": {
    "line-height": "1"
  },
  ".line-height-ratio-1000\\!": {
    "line-height": "1 !important"
  },
  ".line-height-ratio-1125": {
    "line-height": "1.125"
  },
  ".line-height-ratio-1125\\!": {
    "line-height": "1.125 !important"
  },
  ".line-height-ratio-1250": {
    "line-height": "1.25"
  },
  ".line-height-ratio-1250\\!": {
    "line-height": "1.25 !important"
  },
  ".line-height-normal": {
    "line-height": "1rem"
  },
  ".line-height-normal\\!": {
    "line-height": "1rem !important"
  },
  ".line-height-12": {
    "line-height": "0.75rem"
  },
  ".line-height-12\\!": {
    "line-height": "0.75rem !important"
  },
  ".line-height-20": {
    "line-height": "1.25rem"
  },
  ".line-height-20\\!": {
    "line-height": "1.25rem !important"
  },
  ".line-height-24": {
    "line-height": "1.5rem"
  },
  ".line-height-24\\!": {
    "line-height": "1.5rem !important"
  },
  ".line-height-28": {
    "line-height": "1.75rem"
  },
  ".line-height-28\\!": {
    "line-height": "1.75rem !important"
  },
  ".line-height-32": {
    "line-height": "2rem"
  },
  ".line-height-32\\!": {
    "line-height": "2rem !important"
  },
  ".line-height-36": {
    "line-height": "2.25rem"
  },
  ".line-height-36\\!": {
    "line-height": "2.25rem !important"
  },
  ".line-height-42": {
    "line-height": "2.625rem"
  },
  ".line-height-42\\!": {
    "line-height": "2.625rem !important"
  },
  ".line-height-52": {
    "line-height": "3.25rem"
  },
  ".line-height-52\\!": {
    "line-height": "3.25rem !important"
  },
  ".reset-line-height": {
    "line-height": "inherit"
  },
  ".reset-line-height\\!": {
    "line-height": "inherit !important"
  },
  ".letter-spacing-06em": {
    "letter-spacing": "0.06em"
  },
  ".letter-spacing-06em\\!": {
    "letter-spacing": "0.06em !important"
  },
  ".letter-spacing-n01em": {
    "letter-spacing": "-0.01em"
  },
  ".letter-spacing-n01em\\!": {
    "letter-spacing": "-0.01em !important"
  },
  ".vertical-align-baseline": {
    "vertical-align": "baseline"
  },
  ".vertical-align-baseline\\!": {
    "vertical-align": "baseline !important"
  },
  ".vertical-align-middle": {
    "vertical-align": "middle"
  },
  ".vertical-align-middle\\!": {
    "vertical-align": "middle !important"
  },
  ".vertical-align-top": {
    "vertical-align": "top"
  },
  ".vertical-align-top\\!": {
    "vertical-align": "top !important"
  },
  ".vertical-align-bottom": {
    "vertical-align": "bottom"
  },
  ".vertical-align-bottom\\!": {
    "vertical-align": "bottom !important"
  },
  ".vertical-align-text-bottom": {
    "vertical-align": "text-bottom"
  },
  ".vertical-align-text-bottom\\!": {
    "vertical-align": "text-bottom !important"
  },
  ".visibility-hidden": {
    "visibility": "hidden"
  },
  ".visibility-hidden\\!": {
    "visibility": "hidden !important"
  },
  ".visibility-visible": {
    "visibility": "visible"
  },
  ".visibility-visible\\!": {
    "visibility": "visible !important"
  },
  ".z-index-0": {
    "z-index": "0"
  },
  ".z-index-0\\!": {
    "z-index": "0 !important"
  },
  ".z-index-1": {
    "z-index": "1"
  },
  ".focus-z-index-1": {
    "&:focus": {
      "z-index": "1"
    }
  },
  ".z-index-1\\!": {
    "z-index": "1 !important"
  },
  ".focus-z-index-1\\!": {
    "&:focus": {
      "z-index": "1 !important"
    }
  },
  ".z-index-2": {
    "z-index": "2"
  },
  ".z-index-2\\!": {
    "z-index": "2 !important"
  },
  ".z-index-3": {
    "z-index": "3"
  },
  ".z-index-3\\!": {
    "z-index": "3 !important"
  },
  ".z-index-4": {
    "z-index": "4"
  },
  ".z-index-4\\!": {
    "z-index": "4 !important"
  },
  ".z-index-200": {
    "z-index": "200"
  },
  ".z-index-200\\!": {
    "z-index": "200 !important"
  },
  ".z-index-999": {
    "z-index": "999"
  },
  ".z-index-999\\!": {
    "z-index": "999 !important"
  },
  ".z-index-9999": {
    "z-index": "9999"
  },
  ".z-index-9999\\!": {
    "z-index": "9999 !important"
  }
})
