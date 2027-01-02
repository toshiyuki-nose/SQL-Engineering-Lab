#requires -Version 7.0
<#
.SYNOPSIS
Read-only validation. Run with pwsh -NoProfile -File scripts/validate_repository.ps1
Exit codes: 0 passed (warnings allowed), 1 errors, 2 incomplete scan.
No SQL, Git, network, installation or configuration changes.
#>
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Only emit diagnostic labels. Do not print matching lines or credentials.
function Get-LabContentIssue([string]$Path, [string]$Body) {
    if ($Body -match '(?im)\b(?:sqlplus|connect|conn)\s+\S+?/[^\s@/]+@|^\s*(?:CREATE USER \S+ |ALTER USER \S+ )?IDENTIFIED\s+BY\s+\S+') {
        'Possible embedded credential'
    }
    if ($Path -notmatch '^course\d{2}_') { return }
    if ($Path.EndsWith('.md')) {
        $lines = @(Get-LabProse $Body)
        if (@($lines -match '^ {0,3}#\s+').Count -ne 1) { 'Expected one H1 heading' }
        if ($Body -match '(?im)[A-Z]:\\SQL\\|(?:provided|supplied).*?in (?:the )?chat\b') { 'External local instructions' }
        if ($Path -match '/course(\d+)_lesson\d+\.md$') {
            $courseNumber = $Matches[1]
            if (!($lines -match "\]\(\.\./course$($courseNumber)_README\.md\)")) { 'Missing course navigation' }
        }
    } elseif ($Path -match '\.sql$') {
        if ($Path -match '^course07_') {
            # The six bookstore answers must remain self-contained read-only exercises.
            $statements = ($Body -replace '(?m)--[^\r\n]*','') -split ';'
            foreach ($statement in $statements) {
                if ($statement.Trim() -and $statement -notmatch '^\s*WITH\s+') {
                    'Course 07 expects standalone WITH queries'
                    break
                }
            }
        }
        if ($Path -match '^course0[1-6]_' -and $Body -notmatch '^-- Lab: ') { 'Missing execution header' }
        if ($Body -match '(?im)^SPOOL\s+\S+\.log(?! +CREATE\s*$)') { 'Use SPOOL CREATE to protect prior logs' }
        if ($Path -match '_cleanup\.sql$' -and $Body -notmatch '(?im)^ACCEPT lab_confirm NUMBER DEFAULT 0 ') {
            'Cleanup requires explicit confirmation'
        }
        if ($Body -match '(?im)^(?:INSERT INTO|UPDATE |DELETE FROM|MERGE INTO|CREATE TABLE|DROP TABLE|ALTER TABLE|CREATE SEQUENCE|CREATE VIEW|CREATE INDEX)|^-- Lab: .+ \| (WRITE|DROP) \|') {
            foreach ($key in 'SESSION_USER','CURRENT_SCHEMA','CON_NAME','ISDBA') {
                if ($Body -notmatch "SYS_CONTEXT\('USERENV',\s*'$key'\)") { "Missing session check for $key" }
            }
            if ($Body -notmatch '(?im)^WHENEVER SQLERROR EXIT FAILURE ROLLBACK\s*$' -or
                $Body -notmatch '(?im)^SET AUTOCOMMIT OFF\s*$') { 'Missing transaction safeguards' }
        }
    }
}

function Read-LabTree($Folder, $Prefix, $Tree) {
    foreach ($item in Get-ChildItem -LiteralPath $Folder -Force) {
        if ($item.Name -in '.git','logs' -or $item.Extension -eq '.log') { continue }
        $path = $Prefix + $item.Name
        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -and $item.LinkType) {
            $Tree.Skipped.Add($path)
        } elseif ($item.PSIsContainer) {
            $Tree.Dirs.Add($path)
            Read-LabTree $item.FullName "$path/" $Tree
        } else {
            $Tree.Files.Add($path)
            if ($item.Extension -in '.sql','.md') {
                $body = [IO.File]::ReadAllText($item.FullName)
                foreach ($issue in Get-LabContentIssue $path $body) {
                    $Tree.ContentIssues.Add(@{ Path=$path; Reason=$issue })
                }
            }
            if ($item.Extension -eq '.md') {
                $Tree.Markdown[$path] = $body
            } elseif ($item.Extension -in '.sql','.yml','.yaml','.ps1') {
                # Keep only the paths of blank files, never SQL or workflow contents.
                if ([string]::IsNullOrWhiteSpace([IO.File]::ReadAllText($item.FullName))) {
                    $Tree.BlankFiles.Add($path)
                }
            }
        }
    }
}

function Get-LabProse([string]$Body) {
    # Preserve line numbers while ignoring code examples.
    $fence = ''
    foreach ($line in $Body -split '\r?\n') {
        if ($fence) {
            if ($line -match $fence) { $fence = '' }
            ''
        } elseif ($line -match '^ {0,3}(`{3,}|~{3,})') {
            $fence = '^ {0,3}' + $Matches[1][0] + '{' + $Matches[1].Length + ',}\s*$'
            ''
        } else {
            $line -replace '(`+).*?\1',''
        }
    }
}

function Test-LabInventory($Tree) {
    $files = $Tree.Files
    $dirs = $Tree.Dirs
    $stats = @{ Errors=0; Warnings=0; Links=0; Lessons=0; Courses=0 }
    function Report-LabIssue($Location, $Reason, [switch]$Warn) {
        if ($Warn) { $stats.Warnings++; $level = 'WARN' }
        else { $stats.Errors++; $level = 'ERROR' }
        Write-Host "[$level] $Location - $Reason"
    }
    function Assert-LabFile($Path) {
        if ($Path -cnotin $files) { Report-LabIssue $Path 'Required file missing or case mismatch' }
    }
    function Test-LabSequence($Numbers, $Minimum, $Location, $Kind) {
        $last = $Minimum
        foreach ($n in $Numbers) { $last = [Math]::Max($last,[int]$n) }
        for ($i=1; $i -le $last; $i++) {
            $key = '{0:D2}' -f $i
            if ($key -notin $Numbers) { Report-LabIssue $Location "Missing $Kind$key" }
        }
    }
    foreach ($issue in $Tree.ContentIssues) { Report-LabIssue $issue.Path $issue.Reason }
    foreach ($path in $Tree.Skipped) { Report-LabIssue $path 'Skipped filesystem link' -Warn }
    foreach ($path in $Tree.BlankFiles) {
        Report-LabIssue $path 'Empty or whitespace-only file'
    }
    foreach ($path in @('.github/workflows/validate.yml','README.md','AGENTS.md','docs/oracle_environment.md',
        'docs/learning_guide.md','docs/course02_replay.md','docs/practice_sheet.md',
        'docs/database_safety.md','docs/sql_standards.md','templates/README.md',
        'templates/course_readme.md','templates/lesson.md','templates/lesson.sql',
        'templates/setup.sql','templates/cleanup.sql')) { Assert-LabFile $path }

    # Known lesson dependencies. Do not require setup/cleanup for other lessons.
    $requiredHelpers = @{
        course01_lesson05 = @('cleanup')
        course02_lesson02 = @('setup','cleanup')
        course02_lesson04 = @('setup')
        course03_lesson02 = @('setup')
        course03_lesson04 = @('setup')
        course06_lesson02 = @('cleanup')
        course06_lesson03 = @('cleanup')
        course06_lesson04 = @('cleanup')
        course06_lesson05 = @('cleanup')
        course06_lesson06 = @('cleanup')
    }

    # Enforce exact case even on Windows. Keep existing courses as a minimum.
    $counts = @{}
    foreach ($course in $dirs | Sort-Object) {
        if ($course.Contains('/') -or $course -cin 'templates','docs','scripts','.github') { continue }
        if ($course -cnotmatch '^course(?!00)([0-9]{2})_[a-z0-9]+(?:_[a-z0-9]+)*$') {
            Report-LabIssue $course 'Expected courseNN_topic or support directory' -Warn:($course -notmatch '^(course|lesson)')
            continue
        }
        $id = $Matches[1]
        if ($counts.ContainsKey($id)) { Report-LabIssue $course 'Duplicate course number' }
        $stats.Courses++
        $overview = "$course/course$($id)_README.md"
        Assert-LabFile $overview
        $numbers = @{}
        foreach ($path in $dirs) {
            if (!$path.StartsWith("$course/")) { continue }
            $name = $path.Substring($course.Length + 1)
            if ($name.Contains('/')) {
                Report-LabIssue $path 'Unexpected nested directory' -Warn:($name -notmatch '/lesson')
                continue
            }
            if ($name -cnotmatch '^lesson(?!00)([0-9]{2})_[a-z0-9]+(?:_[a-z0-9]+)*$') {
                Report-LabIssue $path 'Expected lessonNN_topic'
                continue
            }
            $num = $Matches[1]
            if ($numbers.ContainsKey($num)) { Report-LabIssue $path 'Duplicate lesson number' }
            $numbers[$num] = $true
            $stats.Lessons++
            $base = "course$($id)_lesson$num"
            Assert-LabFile "$path/$base.md"
            foreach ($suffix in $requiredHelpers[$base]) {
                Assert-LabFile "$path/$($base)_$suffix.sql"
            }
            switch ($base) {
                'course01_lesson01' { } # Overview only
                'course01_lesson04' {
                    Assert-LabFile "$path/$($base)_sys.sql"
                    Assert-LabFile "$path/$($base)_user.sql"
                }
                default { Assert-LabFile "$path/$base.sql" }
            }
            foreach ($file in $files) {
                if (!$file.StartsWith("$path/")) { continue }
                $leaf = $file.Substring($path.Length + 1)
                if ($leaf -cnotmatch "^$base(\.md|(_(setup|cleanup|sys|user))?\.sql)$") {
                    Report-LabIssue $file "Unexpected lesson file; expected $base" -Warn:($leaf -notmatch '\.(sql|md)$')
                }
            }
        }
        $counts[$id] = $numbers.Count
        $minimum = if ($id -eq '01') { 5 } elseif ([int]$id -le 7) { 6 } else { 1 }
        Test-LabSequence $numbers.Keys $minimum $course 'lesson'
        foreach ($file in $files) {
            if ($file -cmatch "^$course/[^/]+$" -and $file -cne $overview) {
                Report-LabIssue $file 'Unexpected course-level file' -Warn:($file -notmatch '\.(sql|md)$')
            }
        }
    }
    Test-LabSequence $counts.Keys 7 '.' 'course'
    foreach ($file in $files) {
        if ($file -match '^(course[^/]*|lesson[^/]*|[^/]+\.sql)$') {
            Report-LabIssue $file 'Misplaced curriculum file'
        }
    }
    $prose = @{}
    foreach ($doc in $Tree.Markdown.Keys) {
        if ([string]::IsNullOrWhiteSpace($Tree.Markdown[$doc])) {
            Report-LabIssue $doc 'Empty or whitespace-only file'
        }
        $prose[$doc] = @(Get-LabProse $Tree.Markdown[$doc])
    }
    $listed = @{}
    foreach ($line in $prose['README.md']) {
        if ($line -match '^\|\s*\[(\d\d)\]\([^)]+\)\s*\|[^|]*\|\s*(\d+)\s*\|') {
            $id = $Matches[1]
            $listed[$id] = $true
            if ($counts[$id] -ne [int]$Matches[2]) {
                Report-LabIssue 'README.md' "Course $id lesson count differs from tree" -Warn
            }
        } elseif ($line -match '^\|\s*\**Total\**\s*\|\s*\|\s*\**(\d+)' -or
                  $line -match '(\d+)\s+lessons in total') {
            if ([int]$Matches[1] -ne $stats.Lessons) {
                Report-LabIssue 'README.md' "Expected total $($stats.Lessons), found $($Matches[1])" -Warn
            }
        }
    }
    foreach ($id in $counts.Keys) {
        if (!$listed.ContainsKey($id)) { Report-LabIssue 'README.md' "Course $id missing from progress table" -Warn }
    }

    # Check inline links, images and reference definitions against the inventory.
    # Never open a target. Decode URL escapes and handle repository-root paths.
    $pattern = '(?:\]\(\s*|^ {0,3}\[[^\]]+\]:\s*)(?:<([^>]+)>|((?:[^\s()<>]|\([^()]*\))+))'
    # Explicit [text][id] and collapsed [text][] links, including images.
    # Bare [text] may be ordinary prose. Definitions are scoped to one document.
    $definition = '^ {0,3}\[([^\[\]]+)\]:[ \t]*(?:<[^>]+>|\S+)'
    $reference = '(?<!\\)\[([^\[\]]*)\]\[([^\[\]]*)\](?!\()'
    foreach ($doc in $prose.Keys | Sort-Object) {
        # PowerShell hashtable keys are case-insensitive. Allow forward references.
        $labels = @{}
        foreach ($line in $prose[$doc]) {
            if ($line -match $definition) {
                $labels[($Matches[1].Trim() -replace '\s+',' ')] = $true
            }
        }
        $lineNo = 0
        foreach ($line in $prose[$doc]) {
            $lineNo++
            foreach ($ref in [regex]::Matches($line,$reference)) {
                $label = $ref.Groups[2].Value
                if (!$label) { $label = $ref.Groups[1].Value }
                $label = $label.Trim() -replace '\s+',' '
                if (!$labels.ContainsKey($label)) {
                    Report-LabIssue "$($doc):$lineNo" "Undefined Markdown reference: [$label]"
                }
            }
            foreach ($link in [regex]::Matches($line,$pattern)) {
                $url = $link.Groups[1].Value + $link.Groups[2].Value
                if ($url -match '^(?:[a-z][a-z0-9+.-]*:|//)') { continue }
                $stats.Links++
                $location = "$($doc):$lineNo"
                $parts = $url -split '#',2
                $relative = [Uri]::UnescapeDataString(($parts[0] -split '\?',2)[0]).Replace('\','/')
                $target = $doc
                if ($relative) {
                    $stack = [Collections.Generic.List[string]]::new()
                    if (!$relative.StartsWith('/') -and $doc.Contains('/')) {
                        $stack.AddRange([string[]]($doc.Substring(0,$doc.LastIndexOf('/')) -split '/'))
                    }
                    $outside = $false
                    foreach ($part in $relative.Split('/')) {
                        if ($part -in '','.') { continue }
                        if ($part -eq '..') {
                            if (!$stack.Count) { $outside = $true; break }
                            $stack.RemoveAt($stack.Count - 1)
                        } else { $stack.Add($part) }
                    }
                    if ($outside) { Report-LabIssue $location 'Link leaves repository'; continue }
                    $target = $stack -join '/'
                }
                if ($target -and $target -cnotin $files -and $target -cnotin $dirs) {
                    Report-LabIssue $location "Missing internal link target or case mismatch: $target"
                } elseif ($parts.Count -gt 1 -and $parts[1] -and $prose.ContainsKey($target)) {
                    # Heading slugs are approximate. Do not fail CI for custom anchors.
                    $slug = [Uri]::UnescapeDataString($parts[1])
                    $found = $false
                    foreach ($heading in $prose[$target]) {
                        if ($heading -match '^ {0,3}#{1,6}\s+(.+)$') {
                            $key = $Matches[1].Trim().ToLowerInvariant() -replace '[^\p{L}\p{N}_ -]','' -replace ' ','-'
                            if ($key -ceq $slug) { $found = $true; break }
                        }
                    }
                    if (!$found) { Report-LabIssue $location "Verify heading in $target" -Warn }
                }
            }
        }
    }
    $sqlCount = @($files | Where-Object { $_ -match '^course.*/.*\.sql$' }).Count
    Write-Host "Courses=$($stats.Courses) Lessons=$($stats.Lessons) LessonSQL=$sqlCount Markdown=$($prose.Count) LocalLinks=$($stats.Links)"
    Write-Host "Errors=$($stats.Errors) Warnings=$($stats.Warnings)"
    if ($stats.Errors) { return 1 }
    return 0
}

try {
    $tree = @{
        Files = [Collections.Generic.List[string]]::new()
        Dirs = [Collections.Generic.List[string]]::new()
        BlankFiles = [Collections.Generic.List[string]]::new()
        ContentIssues = [Collections.Generic.List[object]]::new()
        Markdown = @{}
        Skipped = [Collections.Generic.List[string]]::new()
    }
    Read-LabTree (Split-Path -Parent $PSScriptRoot) '' $tree
    exit (Test-LabInventory $tree)
} catch {
    [Console]::Error.WriteLine("[ERROR] Scan failed at line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)")
    exit 2
}
