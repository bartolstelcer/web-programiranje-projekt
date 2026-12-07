const API = 'api';
let trenutniKorisnik = null;

/* Pomoćna funkcija za sve AJAX zahtjeve (JSON) */
async function zahtjev(url, metoda = 'GET', tijelo) {
    const odgovor = await fetch(`${API}/${url}`, {
        method: metoda,
        headers: { 'Content-Type': 'application/json' },
        body: tijelo ? JSON.stringify(tijelo) : undefined
    });
    const podaci = await odgovor.json().catch(() => ({}));
    if (!odgovor.ok) throw new Error(podaci.error || 'Došlo je do greške');
    return podaci;
}

function prikaziPoruku(el, tekst, uspjeh = false) {
    if (!el) return;
    el.textContent = tekst;
    el.className = 'mt-3 ' + (uspjeh ? 'text-success' : 'text-danger');
}

/* Prikaz/skrivanje stavki u navigaciji ovisno o prijavi */
function azurirajNavigaciju() {
    const prijavljen = trenutniKorisnik !== null;
    const postavi = (id, vidljivo) => {
        const el = document.getElementById(id);
        if (el) el.classList.toggle('d-none', !vidljivo);
    };
    postavi('nav-prijava', !prijavljen);
    postavi('nav-registracija', !prijavljen);
    postavi('nav-korisnik', prijavljen);
    postavi('nav-odjava', prijavljen);

    const ime = document.getElementById('korisnik-ime');
    if (ime && prijavljen) {
        ime.textContent = `${trenutniKorisnik.username} (${trenutniKorisnik.role})`;
    }
}

/* Provjera je li korisnik već prijavljen (sesija na poslužitelju) */
async function provjeriPrijavu() {
    try {
        trenutniKorisnik = (await zahtjev('auth/me')).user;
    } catch {
        trenutniKorisnik = null;
    }
    azurirajNavigaciju();
    document.dispatchEvent(new Event('korisnik-spreman'));
}

/* ---------- Registracija ---------- */
const regForma = document.getElementById('registracija-forma');
if (regForma) {
    regForma.addEventListener('submit', async (e) => {
        e.preventDefault();
        const poruka = document.getElementById('poruka');
        const zaporka = document.getElementById('zaporka').value;

        if (zaporka !== document.getElementById('zaporka_opet').value) {
            return prikaziPoruku(poruka, 'Zaporke se ne podudaraju.');
        }
        if (zaporka.length < 6) {
            return prikaziPoruku(poruka, 'Zaporka mora imati barem 6 znakova.');
        }

        try {
            await zahtjev('users', 'POST', {
                firstName: document.getElementById('ime').value,
                lastName: document.getElementById('prezime').value,
                email: document.getElementById('email').value,
                password: zaporka,
                role: document.getElementById('uloga').value
            });
            prikaziPoruku(poruka, 'Registracija uspješna! Preusmjeravam na prijavu...', true);
            setTimeout(() => location.href = 'prijava.html', 1200);
        } catch (err) {
            prikaziPoruku(poruka, err.message);
        }
    });
}

/* ---------- Prijava ---------- */
const prijavaForma = document.getElementById('prijava-forma');
if (prijavaForma) {
    prijavaForma.addEventListener('submit', async (e) => {
        e.preventDefault();
        const poruka = document.getElementById('poruka');
        try {
            await zahtjev('auth/login', 'POST', {
                email: document.getElementById('email').value,
                password: document.getElementById('zaporka').value
            });
            location.href = 'index.html';
        } catch (err) {
            prikaziPoruku(poruka, err.message);
        }
    });
}

/* ---------- Odjava ---------- */
const gumbOdjava = document.getElementById('gumb-odjava');
if (gumbOdjava) {
    gumbOdjava.addEventListener('click', async (e) => {
        e.preventDefault();
        await zahtjev('auth/logout', 'POST').catch(() => {});
        trenutniKorisnik = null;
        location.href = 'index.html';
    });
}

provjeriPrijavu();