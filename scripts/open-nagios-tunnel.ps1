$KeyPath = "C:\Users\swaTI\Downloads\Nagios-Monitoring-Key (1).pem"
$Server  = "ubuntu@15.252.108.200"

Write-Host "Starting secure SSH tunnel to AWS EC2 ($Server)..." -ForegroundColor Green
Write-Host "  Nagios Dashboard : http://localhost:18080/nagios/  (User: nagiosadmin)" -ForegroundColor Cyan
Write-Host "  Nginx Web Server : http://localhost:18081/" -ForegroundColor Cyan
Write-Host "Press Ctrl + C to close the tunnel when done." -ForegroundColor Yellow

ssh -i $KeyPath -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -L 18080:127.0.0.1:80 -L 18081:127.0.0.1:8081 $Server
