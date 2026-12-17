// Called by conceptual.html.primary.js of the default template, before and after it transforms the model of a page.

exports.preTransform = function (model) {
  return model;
}

/**
 * The upgrade steps of the upgrade guide are written as "### Stride-4.5.0-P2 Title". Their anchor is the ID in lowercase, the
 * address Stride links to (docfx would drop its dots), and the ID gets the step-id class, which draws it under the title.
 * The other sections of the upgrade guide, and the highlights that a patch release added to the release notes, start with
 * the versions that changed them, a paragraph such as "Since Stride 4.5.3, changed in 4.5.11", which gets the since-version
 * class: it's drawn in gray under the title, and main.js reads it in the upgrade guide.
 */
exports.postTransform = function (model) {
  const path = model._path || "";
  if (/(^|\/)(upgrade|release-notes)\/[^\/]+\.(md|html)$/.test(path) && model.conceptual) {
    model.conceptual = model.conceptual.replace(
      /(<\/h[34]>\s*)<p\b([^>]*)>(Since Stride \d+\.\d+\.\d+(?:, changed in \d+\.\d+\.\d+(?:(?:,| and) \d+\.\d+\.\d+)*)?)<\/p>/g,
      '$1<p class="since-version"$2>$3</p>');
  }
  if (/(^|\/)upgrade\/[^\/]+\.(md|html)$/.test(path) && model.conceptual) {
    // The headings also have attributes that docfx removes later (sourcefile, sourcestartlinenumber...)
    model.conceptual = model.conceptual.replace(
      /<h3\b([^>]*)>([A-Za-z][\w.]*-\d+\.\d+\.\d+-[A-Z]\d+) /g,
      function (match, attributes, id) {
        return '<h3 id="' + id.toLowerCase() + '"' + attributes.replace(/\s+id="[^"]*"/, '') + '><span class="step-id">' + id + '</span> ';
      });
  }
  return model;
}
