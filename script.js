/* Koristi funkcije iz auth.js: zahtjev(), prikaziPoruku(), trenutniKorisnik */
let sveIgre = [];

function el(tag, klasa, tekst) {
    const e = document.createElement(tag);
    if (klasa) e.className = klasa;
    if (tekst !== undefined) e.textContent = tekst;
    return e;
}

/* ---------- Dohvat i prikaz igara ---------- */
async function ucitajIgre() {
    try {
        sveIgre = (await zahtjev('games')).games;
        prikaziIgre();
    } catch (err) {
        document.getElementById('popis-igara').textContent = err.message;
    }
}

function prikaziIgre() {
    const trazeno = document.getElementById('trazi').value.toLowerCase();
    const popis = document.getElementById('popis-igara');
    popis.innerHTML = '';

    const filtrirane = sveIgre.filter(g =>
        g.title.toLowerCase().includes(trazeno) ||
        g.category.toLowerCase().includes(trazeno));

    if (filtrirane.length === 0) {
        popis.appendChild(el('p', 'text-muted', 'Nema igara koje odgovaraju pretrazi.'));
        return;
    }

    filtrirane.forEach(g => {
        const stupac = el('div', 'col-12 col-md-6 col-lg-4');
        const kartica = el('div', 'card h-100 shadow-sm');
        const tijelo = el('div', 'card-body d-flex flex-column');

        tijelo.appendChild(el('h5', 'card-title', g.title));
        tijelo.appendChild(el('h6', 'card-subtitle mb-2 text-muted', `${g.category} • ${g.publisher}`));
        tijelo.appendChild(el('p', 'card-text', g.description));
        tijelo.appendChild(el('p', 'small text-muted mb-1',
            'Izlazak: ' + new Date(g.releaseDate).toLocaleDateString('hr-HR')));
        tijelo.appendChild(el('p', 'small text-muted mb-2',
            'Ocjena korisnika: ' + Number(g.rating).toFixed(1) + ' / 5'));
        tijelo.appendChild(el('p', 'fw-bold mt-auto', Number(g.price).toFixed(2) + ' €'));

        /* Uredi/Obriši vidi samo developer koji je dodao igru */
        if (trenutniKorisnik &&
            trenutniKorisnik.role === 'developer' &&
            g.developerId === trenutniKorisnik.id) {

            const uredi = el('button', 'btn btn-sm btn-outline-primary me-2', 'Uredi');
            uredi.onclick = () => popuniFormu(g);

            const obrisi = el('button', 'btn btn-sm btn-outline-danger', 'Obriši');
            obrisi.onclick = () => obrisiIgru(g.id);

            const grupa = el('div');
            grupa.append(uredi, obrisi);
            tijelo.appendChild(grupa);
        }

        kartica.appendChild(tijelo);
        stupac.appendChild(kartica);
        popis.appendChild(stupac);
    });
}

/* ---------- Izdavači u padajućem izborniku ---------- */
async function ucitajIzdavace() {
    const select = document.getElementById('igra-izdavac');
    const { publishers } = await zahtjev('publishers');
    select.innerHTML = '';
    publishers.forEach(p => select.add(new Option(p.name, p.id)));
}

/* ---------- Forma za dodavanje / uređivanje ---------- */
function popuniFormu(g) {
    document.getElementById('igra-id').value = g.id;
    document.getElementById('igra-naziv').value = g.title;
    document.getElementById('igra-kategorija').value = g.category;
    document.getElementById('igra-datum').value = g.releaseDate;
    document.getElementById('igra-cijena').value = g.price;
    document.getElementById('igra-izdavac').value = g.publisherId;
    document.getElementById('igra-opis').value = g.description;
    document.getElementById('forma-naslov').textContent = 'Uredi igru';
    document.getElementById('developer-panel').scrollIntoView({ behavior: 'smooth' });
}

function resetirajFormu() {
    document.getElementById('igra-forma').reset();
    document.getElementById('igra-id').value = '';
    document.getElementById('forma-naslov').textContent = 'Dodaj novu igru';
}

async function obrisiIgru(id) {
    if (!confirm('Sigurno želite obrisati ovu igru?')) return;
    try {
        await zahtjev(`games/${encodeURIComponent(id)}`, 'DELETE');
        await ucitajIgre();
    } catch (err) {
        alert(err.message);
    }
}

document.getElementById('trazi').addEventListener('input', prikaziIgre);
document.getElementById('igra-odustani').addEventListener('click', resetirajFormu);

document.getElementById('igra-forma').addEventListener('submit', async (e) => {
    e.preventDefault();
    const poruka = document.getElementById('igra-poruka');
    const id = document.getElementById('igra-id').value;

    const tijelo = {
        title: document.getElementById('igra-naziv').value,
        category: document.getElementById('igra-kategorija').value,
        releaseDate: document.getElementById('igra-datum').value,
        price: document.getElementById('igra-cijena').value,
        publisherId: document.getElementById('igra-izdavac').value,
        description: document.getElementById('igra-opis').value
    };

    try {
        if (id) {
            await zahtjev(`games/${encodeURIComponent(id)}`, 'PUT', tijelo);
        } else {
            await zahtjev('games', 'POST', tijelo);
        }
        prikaziPoruku(poruka, 'Spremljeno.', true);
        resetirajFormu();
        await ucitajIgre();
    } catch (err) {
        prikaziPoruku(poruka, err.message);
    }
});

/* ---------- Pokretanje kad je poznato tko je prijavljen ---------- */
document.addEventListener('korisnik-spreman', async () => {
    const panel = document.getElementById('developer-panel');
    const jeDeveloper = trenutniKorisnik && trenutniKorisnik.role === 'developer';
    panel.classList.toggle('d-none', !jeDeveloper);
    if (jeDeveloper) await ucitajIzdavace();
    ucitajIgre();
});