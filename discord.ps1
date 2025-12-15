Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function Send-DiscordMessage {
    param(
        [string]$WebhookUrl,
        [string]$Message
    )

    $payload = @{ content = $Message } | ConvertTo-Json
    Invoke-RestMethod -Uri $WebhookUrl -Method Post -ContentType "application/json" -Body $payload
}

# --- Fenêtre principale ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "Discord Webhook Sender"
$form.Size = New-Object System.Drawing.Size(450,250)
$form.StartPosition = "CenterScreen"

# --- Champ Webhook ---
$labelWebhook = New-Object System.Windows.Forms.Label
$labelWebhook.Text = "Webhook URL :"
$labelWebhook.Location = New-Object System.Drawing.Point(20,20)
$labelWebhook.AutoSize = $true

$textWebhook = New-Object System.Windows.Forms.TextBox
$textWebhook.Size = New-Object System.Drawing.Size(380,20)
$textWebhook.Location = New-Object System.Drawing.Point(20,40)

# --- Zone de texte pour le message ---
$textBox = New-Object System.Windows.Forms.TextBox
$textBox.Multiline = $true
$textBox.Size = New-Object System.Drawing.Size(380,80)
$textBox.Location = New-Object System.Drawing.Point(20,80)

# --- Bouton envoyer ---
$button = New-Object System.Windows.Forms.Button
$button.Text = "Envoyer"
$button.Size = New-Object System.Drawing.Size(100,30)
$button.Location = New-Object System.Drawing.Point(20,170)

# --- Label statut ---
$status = New-Object System.Windows.Forms.Label
$status.Text = "Pret à envoyer..."
$status.AutoSize = $true
$status.Location = New-Object System.Drawing.Point(140,175)

# --- Action bouton ---
$button.Add_Click({
    $webhookUrl = $textWebhook.Text
    $message = $textBox.Text

    if ([string]::IsNullOrWhiteSpace($webhookUrl)) {
        $status.Text = "Webhook manquant "
    }
    elseif ([string]::IsNullOrWhiteSpace($message)) {
        $status.Text = "Message vide "
    }
    else {
        try {
            Send-DiscordMessage -WebhookUrl $webhookUrl -Message $message
            $status.Text = "Message envoye "
            $textBox.Clear()
        }
        catch {
            $status.Text = "Erreur: $($_.Exception.Message)"
        }
    }
})

# --- Ajout des contrôles ---
$form.Controls.AddRange(@($labelWebhook, $textWebhook, $textBox, $button, $status))

# --- Lancer ---
[void]$form.ShowDialog()