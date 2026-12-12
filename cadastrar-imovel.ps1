Add-Type -AssemblyName System.Drawing
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
$ti = (Get-Culture).TextInfo

Write-Host "=== CADASTRO RAPIDO DE IMOVEL - IMOVEIS & CIA ===" -ForegroundColor Cyan
$proximoNum = (Get-ChildItem "$PWD\_imoveis\*.md").Count + 101
$codigo = Read-Host "Codigo do imovel (Enter para IMV-$proximoNum)"
if ([string]::IsNullOrWhiteSpace($codigo)) { $codigo = "IMV-$proximoNum" }

$titulo = Read-Host "Titulo do anuncio (ex: Apartamento 2/4 no Cabula)"
$finalidade = $ti.ToTitleCase((Read-Host "Finalidade (Venda ou Aluguel)").Trim().ToLower())
$tipo = $ti.ToTitleCase((Read-Host "Tipo (Apartamento, Casa, Cobertura ou Comercial)").Trim().ToLower())
$bairro = $ti.ToTitleCase((Read-Host "Bairro (ex: Cabula)").Trim().ToLower())

$precoInput = (Read-Host "Valor (ex: 250.000 ou 2.500 / mes)").Trim()
$preco = if ($precoInput -notmatch '^R\$') { "R$ $precoInput" } else { $precoInput }

$quartos = Read-Host "Numero de quartos"
$banheiros = Read-Host "Numero de banheiros"
$vagas = Read-Host "Numero de vagas"
$area = Read-Host "Area em m2 (apenas numero)"
$descricao = Read-Host "Descricao completa do imovel"

$nomeArquivo = ($codigo + "-" + $tipo + "-" + $bairro).ToLower() -replace '[^a-z0-9\-]', '-'
$caminhoFoto = "/assets/img/$nomeArquivo.jpg"
$caminhoFotoFisico = "$PWD\assets\img\$nomeArquivo.jpg"

$bmp = New-Object System.Drawing.Bitmap 800, 500
$g = [System.Drawing.Graphics]::FromImage($bmp)
$cor = if ($finalidade -eq "Venda") { "#1e3a8a" } else { "#0f766e" }
$g.Clear([System.Drawing.ColorTranslator]::FromHtml($cor))
$fonte1 = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
$fonte2 = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Regular)
$formato = New-Object System.Drawing.StringFormat
$formato.Alignment = [System.Drawing.StringAlignment]::Center
$g.DrawString($titulo.ToUpper(), $fonte1, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF 30, 170, 740, 80), $formato)
$g.DrawString("$finalidade | $bairro | $preco", $fonte2, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF 30, 260, 740, 50), $formato)
$bmp.Save($caminhoFotoFisico, [System.Drawing.Imaging.ImageFormat]::Jpeg)
$g.Dispose()
$bmp.Dispose()

$conteudoMd = @"
---
layout: imovel
codigo: "$codigo"
titulo: "$titulo"
finalidade: "$finalidade"
tipo: "$tipo"
bairro: "$bairro"
preco: "$preco"
quartos: $quartos
banheiros: $banheiros
vagas: $vagas
area: $area
foto_capa: "$caminhoFoto"
---
$descricao
"@

[System.IO.File]::WriteAllText("$PWD\_imoveis\$nomeArquivo.md", $conteudoMd, $utf8NoBom)
Write-Host "`n✅ Imovel $codigo ($titulo) cadastrado com sucesso!" -ForegroundColor Green