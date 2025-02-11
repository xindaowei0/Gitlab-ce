import fs from 'fs/promises';
import path from 'path';
import matter from 'gray-matter';

// Define critical command patterns to check
const COMMANDS = {
    'promotion': {
        patterns: [
            /gitlab-ctl geo promote/i,
            /gitlab-rake geo:set_secondary_as_primary/i,
            /promote-to-primary-node/i
        ],
        context: /promot.*secondary|secondary.*promot/i
    },
    'maintenance': {
        patterns: [
            /gitlab-ctl stop/i,
            /systemctl disable gitlab-runsvdir/i
        ],
        context: /disable.*primary|stop.*gitlab/i
    }
};

// Define critical procedure locations
const PROCEDURES = {
    'planned_failover': {
        files: ['planned_failover.md'],
        requiredWarnings: {
            'data_loss': /WARNING:.*data.*loss/i,
            'replication': /WARNING:.*replication.*complete/i
        }
    },
    'promotion': {
        files: ['index.md', 'bring_primary_back.md'],
        sections: ['Promoting', 'Promotion']
    }
};

async function analyzeDocs(docsPath) {
    const findings = {
        command_issues: [],
        critical_issues: [],
        files_analyzed: new Set()
    };

    async function processFile(filePath) {
        const content = await fs.readFile(filePath, 'utf8');
        const { data, content: markdownContent } = matter(content);
        const relPath = path.relative(docsPath, filePath);
        findings.files_analyzed.add(relPath);

        // Check for command inconsistencies
        checkCommands(markdownContent, relPath, findings);

        // Check critical procedures
        checkProcedures(markdownContent, relPath, findings);
    }

    async function walkDir(dir) {
        const files = await fs.readdir(dir);
        for (const file of files) {
            const filePath = path.join(dir, file);
            const stat = await fs.stat(filePath);
            if (stat.isDirectory()) {
                await walkDir(filePath);
            } else if (path.extname(file) === '.md') {
                await processFile(filePath);
            }
        }
    }

    await walkDir(docsPath);
    return findings;
}

function checkCommands(content, file, findings) {
    Object.entries(COMMANDS).forEach(([cmdType, config]) => {
        if (config.context.test(content)) {
            const foundCommands = new Set();
            
            config.patterns.forEach(pattern => {
                const matches = content.match(pattern);
                if (matches) {
                    matches.forEach(match => foundCommands.add(match.trim()));
                }
            });

            if (foundCommands.size > 1) {
                findings.command_issues.push({
                    file,
                    type: cmdType,
                    commands: Array.from(foundCommands),
                    context: getContext(content, config.context)
                });
            }
        }
    });
}

function checkProcedures(content, file, findings) {
    Object.entries(PROCEDURES).forEach(([procType, config]) => {
        if (config.files.includes(path.basename(file))) {
            // Check for required warnings
            if (config.requiredWarnings) {
                Object.entries(config.requiredWarnings).forEach(([warning, pattern]) => {
                    if (!pattern.test(content)) {
                        findings.critical_issues.push({
                            file,
                            type: 'missing_warning',
                            warning,
                            procedure: procType,
                            suggestion: `Add ${warning} warning to ${procType} section`
                        });
                    }
                });
            }
        }
    });
}

function getContext(content, pattern) {
    const lines = content.split('\n');
    let context = '';
    
    for (let i = 0; i < lines.length; i++) {
        if (pattern.test(lines[i])) {
            const start = Math.max(0, i - 2);
            const end = Math.min(lines.length, i + 3);
            context = lines.slice(start, end).join('\n');
            break;
        }
    }
    
    return context;
}

function generateReport(findings) {
    let report = 'GitLab Geo Documentation Analysis\n';
    report += '================================\n\n';
    
    if (findings.command_issues.length > 0) {
        report += 'Command Standardization Needed\n';
        report += '---------------------------\n\n';
        
        const groupedIssues = findings.command_issues.reduce((acc, issue) => {
            if (!acc[issue.type]) {
                acc[issue.type] = [];
            }
            acc[issue.type].push(issue);
            return acc;
        }, {});

        Object.entries(groupedIssues).forEach(([type, issues]) => {
            report += `${type} commands:\n`;
            const allCommands = new Set();
            issues.forEach(issue => {
                issue.commands.forEach(cmd => allCommands.add(cmd));
            });
            
            report += '\nInconsistent commands found:\n';
            Array.from(allCommands).forEach(cmd => {
                report += `  ${cmd}\n`;
            });
            
            report += '\nAffected files:\n';
            issues.forEach(issue => {
                report += `- ${issue.file}\n`;
            });
            report += '\n';
        });
    }

    if (findings.critical_issues.length > 0) {
        report += 'Critical Documentation Issues\n';
        report += '--------------------------\n\n';
        
        findings.critical_issues.forEach(issue => {
            report += `File: ${issue.file}\n`;
            report += `Type: ${issue.type}\n`;
            report += `Missing: ${issue.warning}\n`;
            report += `Procedure: ${issue.procedure}\n`;
            report += `Action: ${issue.suggestion}\n\n`;
        });
    }

    if (findings.command_issues.length === 0 && findings.critical_issues.length === 0) {
        report += 'No significant issues found.\n';
    }

    return report;
}

async function main() {
    const docsPath = process.argv[2];
    if (!docsPath) {
        console.error('Please provide the docs directory path');
        process.exit(1);
    }

    try {
        const findings = await analyzeDocs(docsPath);
        const report = generateReport(findings);
        console.log(report);
    } catch (error) {
        console.error('Error analyzing docs:', error);
        process.exit(1);
    }
}

main().catch(console.error);
