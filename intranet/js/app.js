var erabiltzaileId = 0;

document.addEventListener("DOMContentLoaded", function (event) {
    document.getElementById('btnLogin').addEventListener('click', login);
    document.getElementById('btnInsert').addEventListener('click', insert);
    document.getElementById('menuHasiera').addEventListener('click', function () { erakutsi('idHasiera'); });
    document.getElementById('menuIruzkinak').addEventListener('click', function () { erakutsi('idIruzkinOrria'); getAll(); });
    document.getElementById('menuIrten').addEventListener('click', irten);
    erakutsi('idLogin');
})

// Kanpo liburutegirik gabe (jQuery-ren $.ajax ordez): nabigatzailearen fetch() funtzioa.
// Datuak lehen bezala bidaltzen dira: POST, "param" eremuan JSON-a.
function eskaera(url, paramData, funtzioa)
{
    var aukerak = { method: 'GET' };
    if (paramData != null)
    {
        aukerak = {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: new URLSearchParams({ param: JSON.stringify(paramData) })
        };
    }
    fetch(url, aukerak)
        .then(function (erantzuna) {
            if (!erantzuna.ok)
            {
                throw new Error(erantzuna.status + " " + erantzuna.statusText);
            }
            return erantzuna.json();
        })
        .then(funtzioa)
        .catch(function (errorea) {
            alert("An AJAX error occured: " + errorea.message);
        });
}

// Orri bat erakutsi eta besteak ezkutatu. Saioa hasi gabe login orria bakarrik.
function erakutsi(orria)
{
    if (erabiltzaileId == 0)
    {
        orria = 'idLogin';
    }
    var orriak = document.getElementsByClassName('orria');
    for (var i = 0; i < orriak.length; i++)
    {
        orriak[i].style.display = 'none';
    }
    document.getElementById(orria).style.display = 'block';
    document.getElementById('idMenua').style.display = (erabiltzaileId == 0) ? 'none' : 'block';
}

function irten()
{
    erabiltzaileId = 0;
    document.getElementById('inPasahitza').value = '';
    erakutsi('idLogin');
}

function login()
{
    var erabiltzailea = document.getElementById('inErabiltzailea').value;
    var pasahitza = document.getElementById('inPasahitza').value;

    var paramData = {
        'erabiltzailea': erabiltzailea,
        'pasahitza': pasahitza
    };

    eskaera("./PHP/login/index.php", paramData, function (response)
    {
        if (response.msg == "success")
        {
            erabiltzaileId = response.data[0].id;
            document.getElementById('idIzena').innerHTML = response.data[0].izena;
            erakutsi('idHasiera');
        } else {
            alert("Erabiltzailea edo pasahitza ez dira zuzenak");
        }
    });
}

function getAll()
{
    eskaera("./PHP/getAll/index.php", null, function (response)
    {
        if (response.msg == "error")
        {
            alert(response.msg);
        } else {
            document.getElementById('idContainerGet').innerHTML = "<ul id='idIruzkinak'></ul>";
            for (var i = 0; i < response.data.length; i++)
            {
                var botoia = "";
                // Ezabatu botoia norberaren iruzkinetan bakarrik
                if (response.data[i].erabiltzaile_id == erabiltzaileId)
                {
                    botoia = " <button type='button' class='btnEzabatu' data-id='" + response.data[i].id + "'>Ezabatu</button>";
                }
                document.getElementById('idIruzkinak').innerHTML += "<li>" + response.data[i].izena + ": " + response.data[i].testua + botoia + "</li>";
            }
            var botoiak = document.getElementsByClassName('btnEzabatu');
            for (var j = 0; j < botoiak.length; j++)
            {
                botoiak[j].addEventListener('click', ezabatu);
            }
        }
    });
}

function ezabatu(event)
{
    var paramData = {
        'id': event.target.getAttribute('data-id'),
        'erabiltzaile_id': erabiltzaileId
    };

    eskaera("./PHP/delete/index.php", paramData, function (response)
    {
        alert(response.msg);
        getAll();
    });
}

function insert()
{
    if (erabiltzaileId == 0)
    {
        alert("Lehenengo saioa hasi");
        return;
    }

    var testua = document.getElementById('inTestua').value;

    var paramData = {
        'erabiltzaile_id': erabiltzaileId,
        'testua': testua
    };

    eskaera("./PHP/insert/index.php", paramData, function (response)
    {
        alert(response.msg);
        document.getElementById('inTestua').value = '';
        getAll();
    });
}
