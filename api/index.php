<?php
require 'config.php';

function novaSifra($prefiks) {
    return $prefiks . '-' . bin2hex(random_bytes(6));
}

$putanja = trim(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH), '/');
$dio = substr($putanja, strpos($putanja, 'api/') + 4);
$r = explode('/', $dio);
$resurs = $r[0] ?? '';
$akcija = $r[1] ?? null;
$id = ($akcija !== null && $akcija !== '') ? urldecode($akcija) : null;
$m = $_SERVER['REQUEST_METHOD'];
$in = json_decode(file_get_contents('php://input'), true) ?: [];

/* ---------- USERS ---------- */
$stupciK = 'SIFRA_KORISNIKA AS id, IME_KORISNIKA AS firstName, PREZIME_KORISNIKA AS lastName,
            EMAIL_KORISNIKA AS email, ULOGA AS role, DATUM_REGISTRACIJE AS createdAt';

if ($resurs === 'users') {
    if ($m === 'GET' && $id) {                       // GET /api/users/{id}
        $s = $pdo->prepare("SELECT $stupciK FROM KORISNIK WHERE SIFRA_KORISNIKA = ?");
        $s->execute([$id]);
        $u = $s->fetch();
        $u ? odgovor(200, ['user' => $u]) : odgovor(404, ['error' => 'Korisnik nije pronađen']);
    }
    if ($m === 'GET') {                              // GET /api/users
        odgovor(200, ['users' => $pdo->query("SELECT $stupciK FROM KORISNIK")->fetchAll()]);
    }
    if ($m === 'POST') {                             // POST /api/users  (registracija)
        $ime = trim($in['firstName'] ?? '');
        $prezime = trim($in['lastName'] ?? '');
        $email = trim($in['email'] ?? '');
        $zaporka = $in['password'] ?? '';
        $uloga = ($in['role'] ?? 'korisnik') === 'developer' ? 'developer' : 'korisnik';

        if ($ime === '' || $prezime === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($zaporka) < 6)
            odgovor(400, ['error' => 'Neispravni podaci (zaporka mora imati barem 6 znakova)']);

        $sifra = novaSifra('K');
        try {
            $s = $pdo->prepare('INSERT INTO KORISNIK (SIFRA_KORISNIKA, IME_KORISNIKA, PREZIME_KORISNIKA, EMAIL_KORISNIKA, ZAPORKA_HASH, ULOGA)
                                VALUES (?,?,?,?,?,?)');
            $s->execute([$sifra, $ime, $prezime, $email, password_hash($zaporka, PASSWORD_DEFAULT), $uloga]);
        } catch (PDOException $e) {
            if ($e->getCode() == 23000) odgovor(409, ['error' => 'Korisnik s tim emailom već postoji']);
            odgovor(500, ['error' => 'Greška na poslužitelju']);
        }
        zapisi($pdo, 'REGISTRACIJA', $sifra, "Uloga: $uloga");
        $s = $pdo->prepare("SELECT $stupciK FROM KORISNIK WHERE SIFRA_KORISNIKA = ?");
        $s->execute([$sifra]);
        odgovor(201, ['user' => $s->fetch()]);
    }
}

/* ---------- AUTH ---------- */
if ($resurs === 'auth') {
    if ($akcija === 'me') {
        odgovor(200, ['user' => $_SESSION['user'] ?? null]);
    }
    if ($akcija === 'login' && $m === 'POST') {
        $s = $pdo->prepare('SELECT * FROM KORISNIK WHERE EMAIL_KORISNIKA = ?');
        $s->execute([trim($in['email'] ?? '')]);
        $k = $s->fetch();
        if (!$k || !password_verify($in['password'] ?? '', $k['ZAPORKA_HASH'])) {
            zapisi($pdo, 'PRIJAVA_NEUSPJESNA', null, $in['email'] ?? '');
            odgovor(401, ['error' => 'Pogrešan email ili zaporka']);
        }
        session_regenerate_id(true);
        $_SESSION['user'] = [
            'id' => $k['SIFRA_KORISNIKA'],
            'username' => $k['IME_KORISNIKA'] . ' ' . $k['PREZIME_KORISNIKA'],
            'role' => $k['ULOGA']
        ];
        zapisi($pdo, 'PRIJAVA', $k['SIFRA_KORISNIKA']);
        odgovor(200, ['user' => $_SESSION['user']]);
    }
    if ($akcija === 'logout' && $m === 'POST') {
        if (!empty($_SESSION['user'])) zapisi($pdo, 'ODJAVA', $_SESSION['user']['id']);
        $_SESSION = [];
        session_destroy();
        odgovor(200, ['message' => 'Odjavljeni ste']);
    }
}

/* ---------- PUBLISHERS ---------- */
if ($resurs === 'publishers' && $m === 'GET') {
    odgovor(200, ['publishers' => $pdo->query('SELECT SIFRA_IZDAVACA AS id, NAZIV_IZDAVACA AS name FROM IZDAVAC')->fetchAll()]);
}

/* ---------- GAMES (CRUD) ---------- */
$upitIgre = 'SELECT i.SIFRA_IGRE AS id, i.NAZIV_IGRE AS title, i.KATEGORIJA_IGRE AS category,
    i.DATUM_IZLASKA_IGRE AS releaseDate, i.CIJENA_IGRE AS price, i.OPIS_IGRE AS description,
    i.PROSJECNA_OCJENA_IGRE AS rating, i.SIFRA_IZDAVACA AS publisherId,
    z.NAZIV_IZDAVACA AS publisher, i.SIFRA_DEVELOPERA AS developerId
    FROM IGRA i JOIN IZDAVAC z ON z.SIFRA_IZDAVACA = i.SIFRA_IZDAVACA';

function podaciIgre($in) {
    $p = [
        trim($in['title'] ?? ''), trim($in['category'] ?? ''), $in['releaseDate'] ?? '',
        $in['price'] ?? '', trim($in['description'] ?? ''), trim($in['publisherId'] ?? ''),
    ];
    if ($p[0] === '' || $p[1] === '' || $p[2] === '' || !is_numeric($p[3]) || $p[3] < 0 || $p[4] === '' || $p[5] === '')
        odgovor(400, ['error' => 'Sva polja su obavezna, a cijena mora biti broj']);
    return $p;
}

if ($resurs === 'games') {
    if ($m === 'GET' && $id) {
        $s = $pdo->prepare("$upitIgre WHERE i.SIFRA_IGRE = ?");
        $s->execute([$id]);
        $g = $s->fetch();
        $g ? odgovor(200, ['game' => $g]) : odgovor(404, ['error' => 'Igra nije pronađena']);
    }
    if ($m === 'GET') {
        odgovor(200, ['games' => $pdo->query("$upitIgre ORDER BY i.NAZIV_IGRE")->fetchAll()]);
    }
    if ($m === 'POST') {
        $u = trebaDevelopera();
        $p = podaciIgre($in);
        $sifra = novaSifra('G');
        try {
            $s = $pdo->prepare('INSERT INTO IGRA (SIFRA_IGRE, NAZIV_IGRE, KATEGORIJA_IGRE, DATUM_IZLASKA_IGRE, CIJENA_IGRE, OPIS_IGRE, SIFRA_IZDAVACA, SIFRA_DEVELOPERA)
                                VALUES (?,?,?,?,?,?,?,?)');
            $s->execute([$sifra, ...$p, $u['id']]);
        } catch (PDOException $e) {
            odgovor(400, ['error' => 'Neispravni podaci (provjerite izdavača i datum)']);
        }
        zapisi($pdo, 'IGRA_DODANA', $u['id'], $p[0]);
        odgovor(201, ['id' => $sifra]);
    }
    if ($m === 'PUT' && $id) {
        $u = trebaDevelopera();
        $p = podaciIgre($in);
        $s = $pdo->prepare('UPDATE IGRA SET NAZIV_IGRE=?, KATEGORIJA_IGRE=?, DATUM_IZLASKA_IGRE=?, CIJENA_IGRE=?, OPIS_IGRE=?, SIFRA_IZDAVACA=?
                            WHERE SIFRA_IGRE=? AND SIFRA_DEVELOPERA=?');
        $s->execute([...$p, $id, $u['id']]);
        $provjera = $pdo->prepare('SELECT 1 FROM IGRA WHERE SIFRA_IGRE=? AND SIFRA_DEVELOPERA=?');
        $provjera->execute([$id, $u['id']]);
        if (!$provjera->fetch()) odgovor(404, ['error' => 'Igra nije pronađena ili nije vaša']);
        zapisi($pdo, 'IGRA_UREDENA', $u['id'], $p[0]);
        odgovor(200, ['message' => 'Igra ažurirana']);
    }
    if ($m === 'DELETE' && $id) {
        $u = trebaDevelopera();
        try {
            $s = $pdo->prepare('DELETE FROM IGRA WHERE SIFRA_IGRE=? AND SIFRA_DEVELOPERA=?');
            $s->execute([$id, $u['id']]);
        } catch (PDOException $e) {
            odgovor(409, ['error' => 'Igra se ne može obrisati jer postoji u narudžbama']);
        }
        if (!$s->rowCount()) odgovor(404, ['error' => 'Igra nije pronađena ili nije vaša']);
        zapisi($pdo, 'IGRA_OBRISANA', $u['id'], "ID $id");
        odgovor(200, ['message' => 'Igra obrisana']);
    }
}

odgovor(404, ['error' => 'Nepoznata krajnja točka']);