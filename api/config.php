<?php
session_start();
header('Content-Type: application/json; charset=utf-8');

function odgovor($kod, $podaci) {
    http_response_code($kod);
    echo json_encode($podaci, JSON_UNESCAPED_UNICODE);
    exit;
}

function trebaPrijavu() {
    if (empty($_SESSION['user'])) odgovor(401, ['error' => 'Morate biti prijavljeni']);
    return $_SESSION['user'];
}

function trebaDevelopera() {
    $u = trebaPrijavu();
    if ($u['role'] !== 'developer') odgovor(403, ['error' => 'Samo developeri imaju pristup']);
    return $u;
}

function zapisi($pdo, $akcija, $korisnikId = null, $opis = null) {
    $s = $pdo->prepare('INSERT INTO DNEVNIK (SIFRA_KORISNIKA, AKCIJA, OPIS, IP_ADRESA) VALUES (?,?,?,?)');
    $s->execute([$korisnikId, $akcija, $opis, $_SERVER['REMOTE_ADDR'] ?? null]);
}

try {
    $pdo = new PDO('mysql:host=localhost;dbname=prodavaonica_igara;charset=utf8mb4', 'root', '', [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
} catch (PDOException $e) {
    odgovor(500, ['error' => 'Baza podataka nije dostupna']);
}