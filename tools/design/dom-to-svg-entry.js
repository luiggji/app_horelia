// Entry for the browser bundle that export_svg.cjs injects into each page.
import { elementToSVG } from 'dom-to-svg';

window.__elementToSVG = elementToSVG;
