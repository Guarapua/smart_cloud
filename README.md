# Nuvem de Pontos (iPhone)

Primeira versão: o ARKit rastreia o iPhone e os pontos aparecem enquanto você anda.
A nuvem é **esparsa** (só os pontos de destaque que o ARKit enxerga). A profundidade
por inteligência artificial e a captura de fotos para o Metashape vêm depois.

## 1. Enviar para o GitHub

1. Crie uma conta no GitHub e um repositório **privado** e vazio.
2. Nesta pasta, rode os comandos, trocando `SEU_USUARIO` e `SEU_REPOSITORIO`.
   O Git já está instalado neste computador; se o PowerShell não reconhecer `git`,
   rode antes:

```powershell
$env:Path += ";C:\Program Files\Git\cmd"
```

```powershell
git init -b main
```

```powershell
git add .
```

```powershell
git commit -m "Primeira versao do app"
```

```powershell
git remote add origin https://github.com/SEU_USUARIO/SEU_REPOSITORIO.git
```

```powershell
git push -u origin main
```

## 2. Baixar o app compilado

No repositório, abra **Actions → Compilar app iOS**, espere o sinal verde e baixe
**NuvemPontos-ipa**. Descompacte para obter `NuvemPontos.ipa`.

Se aparecer um X vermelho, copie a mensagem de erro para corrigirmos.

Repositórios privados têm uma cota mensal gratuita, e o macOS consome essa cota
mais rápido que o Linux. Confira o uso nas configurações de cobrança do GitHub.

## 3. Instalar no iPhone

1. Instale no Windows o iTunes (versão do site da Apple) e o [Sideloadly](https://sideloadly.io).
2. Conecte o iPhone por cabo e toque em **Confiar**.
3. No Sideloadly, escolha o `NuvemPontos.ipa`, informe seu Apple ID e instale.
   O Sideloadly é de terceiros; se preferir, use um Apple ID separado.
4. No iPhone, ative **Ajustes → Privacidade e Segurança → Modo de Desenvolvedor**.
5. Em **Ajustes → Geral → VPN e Gerenciamento de Dispositivos**, confie no seu Apple ID.

Com Apple ID gratuito, o app expira em 7 dias; basta reinstalar.

## 4. Testar

1. Abra o app, permita a câmera e toque em **Iniciar**.
2. Ande devagar, com boa luz, apontando para móveis, quinas e objetos.
3. Toque em **Exportar PLY** e envie o arquivo para o computador.
4. Abra no CloudCompare e compare algumas distâncias com a trena.

Unidades em metros, eixo Z para cima. A origem é o ponto onde o app foi aberto;
não há georreferenciamento.
