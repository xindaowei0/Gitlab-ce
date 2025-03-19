const path = require('path');

module.exports = {
  names: ['unnecessary-traversal'],
  description: 'Links should not use unnecessary directory traversal',
  tags: ['gitlab-docs', 'links'],
  function: (params, onError) => {
    // Get the current file directory name
    const filePath = params.name || '';
    const dirName = path.basename(path.dirname(filePath));
    
    // Process each line
    params.lines.forEach((line, i) => {
      // Regular expression to find markdown links with potential traversal issues
      const linkRegex = /(\[[^\]]+\]\()(\.\.\/([^\/]+)\/)(.*?)(?:\s+"[^"]*")?\)/g;
      
      let match;
      while ((match = linkRegex.exec(line)) !== null) {
        const fullMatch = match[0];         // The entire link
        const linkText = match[1];          // The link text
        const traversalPart = match[2];     // The '../dir/' part
        const traversalDir = match[3];      // Just the 'dir' part
        const targetPath = match[4];        // The rest of the path
        
        // Check if traversal directory matches current directory
        if (traversalDir === dirName) {
          // Calculate positions for precise highlighting
          const linkStart = match.index;
          const traversalStart = fullMatch.indexOf(traversalPart);
          
          onError({
            lineNumber: i + 1,
            range: [linkStart + traversalStart, traversalPart.length],
            detail: `Unnecessary directory traversal '../${traversalDir}/'. Link can be simplified to '[${linkText}](${targetPath})'`,
            fixInfo: {
              editColumn: linkStart + 1,
              deleteCount: fullMatch.length,
              insertText: `[${linkText}](${targetPath})`
            }
          });
        }
      }
    });
  }
};
