// utils/parser.js
function extractJSONFromText(txt) {
  const start = txt.indexOf('{');
  const end = txt.lastIndexOf('}');
  if (start === -1 || end === -1 || end <= start) throw new Error('No JSON block found');
  const raw = txt.slice(start, end + 1);
  return JSON.parse(raw);
}
module.exports = { extractJSONFromText };
