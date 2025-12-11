# Script de Deploy para GitHub Pages - Souto Táxi
# Execute este arquivo no PowerShell para fazer deploy rápido

Write-Host "🚕 SOUTO TÁXI - Deploy para GitHub" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green
Write-Host ""

# Verificar se Git está instalado
try {
    $gitVersion = git --version
    Write-Host "✅ Git instalado: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Git não encontrado. Instale em: https://git-scm.com/downloads" -ForegroundColor Red
    exit
}

# Verificar se já é um repositório Git
if (Test-Path .git) {
    Write-Host "✅ Repositório Git já inicializado" -ForegroundColor Green
} else {
    Write-Host "📦 Inicializando repositório Git..." -ForegroundColor Yellow
    git init
    Write-Host "✅ Repositório inicializado" -ForegroundColor Green
}

# Verificar se há remote configurado
$remote = git remote -v 2>$null
if ($remote) {
    Write-Host "✅ Remote já configurado" -ForegroundColor Green
    Write-Host $remote
} else {
    Write-Host ""
    Write-Host "❓ Configurar repositório remoto?" -ForegroundColor Yellow
    Write-Host "Digite seu nome de usuário do GitHub:" -ForegroundColor Cyan
    $username = Read-Host
    
    Write-Host "Digite o nome do repositório (ex: souto-taxi):" -ForegroundColor Cyan
    $reponame = Read-Host
    
    $repoUrl = "https://github.com/$username/$reponame.git"
    Write-Host "Adicionando remote: $repoUrl" -ForegroundColor Yellow
    git remote add origin $repoUrl
    Write-Host "✅ Remote configurado" -ForegroundColor Green
}

# Verificar arquivos modificados
Write-Host ""
Write-Host "📋 Status do repositório:" -ForegroundColor Yellow
git status --short

# Perguntar se quer fazer commit
Write-Host ""
Write-Host "❓ Deseja fazer commit das alterações? (S/N)" -ForegroundColor Yellow
$commit = Read-Host

if ($commit -eq "S" -or $commit -eq "s") {
    # Adicionar todos os arquivos
    Write-Host "📦 Adicionando arquivos..." -ForegroundColor Yellow
    git add .
    
    # Solicitar mensagem de commit
    Write-Host "Digite a mensagem do commit:" -ForegroundColor Cyan
    $message = Read-Host
    
    if ([string]::IsNullOrWhiteSpace($message)) {
        $message = "Atualização do site - $(Get-Date -Format 'dd/MM/yyyy HH:mm')"
    }
    
    Write-Host "💾 Fazendo commit..." -ForegroundColor Yellow
    git commit -m $message
    Write-Host "✅ Commit realizado" -ForegroundColor Green
    
    # Fazer push
    Write-Host ""
    Write-Host "❓ Deseja enviar para o GitHub (push)? (S/N)" -ForegroundColor Yellow
    $push = Read-Host
    
    if ($push -eq "S" -or $push -eq "s") {
        Write-Host "🚀 Enviando para GitHub..." -ForegroundColor Yellow
        
        # Verificar se é o primeiro push
        $branches = git branch -r 2>$null
        if ([string]::IsNullOrWhiteSpace($branches)) {
            Write-Host "Primeiro push - configurando branch main..." -ForegroundColor Yellow
            git branch -M main
            git push -u origin main
        } else {
            git push
        }
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "✅ Deploy enviado com sucesso!" -ForegroundColor Green
            Write-Host ""
            Write-Host "🌐 Seu site estará disponível em alguns minutos em:" -ForegroundColor Cyan
            
            $remote = git remote get-url origin
            if ($remote -match "github.com[:/](.+)/(.+)\.git") {
                $username = $matches[1]
                $reponame = $matches[2]
                Write-Host "   https://$username.github.io/$reponame/" -ForegroundColor Green
            }
            
            Write-Host ""
            Write-Host "📊 Acompanhe o deploy em:" -ForegroundColor Cyan
            Write-Host "   https://github.com/$username/$reponame/actions" -ForegroundColor Green
        } else {
            Write-Host ""
            Write-Host "❌ Erro ao fazer push" -ForegroundColor Red
            Write-Host "Possíveis soluções:" -ForegroundColor Yellow
            Write-Host "1. Configure suas credenciais do GitHub" -ForegroundColor White
            Write-Host "2. Use um Personal Access Token como senha" -ForegroundColor White
            Write-Host "3. Veja o guia completo em: DEPLOY-GITHUB-PAGES.md" -ForegroundColor White
        }
    }
} else {
    Write-Host "❌ Deploy cancelado" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "✨ Script finalizado!" -ForegroundColor Green
Write-Host "📖 Para mais informações, consulte: DEPLOY-GITHUB-PAGES.md" -ForegroundColor Cyan
Write-Host ""
