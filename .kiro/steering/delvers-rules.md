# Delvers Development Rules

- Luau code, task.wait, game:GetService. Plain UTF-8 WITHOUT BOM for every file.

- Never run a formatter. Only "stylua --check Scripts".

- Never rewrite a whole file from memory. Use small edits. If a file looks broken, STOP and report.

- Edit only the files the prompt names.

- Never run "git push". Never ask for tokens or passwords.

- Use the rokit PATH prefix: $env:Path += ";$env:USERPROFILE\.rokit\bin"

- After every task, run: .\review.ps1 -Message "<short message>" and paste its summary in the reply.

- Use the exact reply format the prompt asks for. If you cannot do something, say "I cannot do this".
