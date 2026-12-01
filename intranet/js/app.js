// saioa hasi duen erabiltzailearen id-a (login-ean jasotzen da)
var erabiltzaileId = 0;

document.addEventListener("DOMContentLoaded", function (event) {
    document.getElementById('btnLogin').addEventListener('click', login);   // btnLogin sakatzean, login exekutatu
    document.getElementById('btnInsert').addEventListener('click', insert); // btnInsert sakatzean, insert exekutatu
})

function login()
{
    // Erabiltzaileak sartutako datuak irakurri
    var erabiltzailea = document.getElementById('inErabiltzailea').value;
    var pasahitza = document.getElementById('inPasahitza').value;

    // JSON bezala enpaketatu irakurritakoa
    var paramData = {
        'erabiltzailea': erabiltzailea,
        'pasahitza': pasahitza
    };

    // Paketea bidali eta erantzun bat jaso
    $.ajax({
        url: "./PHP/login/index.php",
        type: 'POST',
        dataType: 'json',
        data: { param: JSON.stringify(paramData) },
        success: function (response)
        {
            if (response.msg == "success")
            {
                erabiltzaileId = response.data[0].id;
                alert("Ongi etorri, " + response.data[0].izena);
                getAll(); // iruzkinak kargatu
            } else {
                alert("Erabiltzailea edo pasahitza ez dira zuzenak");
            }
        },
        error: function (xhr) {
            alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
        }
    });
}

function getAll()
{
    $.ajax({
        url: "./PHP/getAll/index.php",
        dataType: 'json',
        success: function (response)
        {
            if (response.msg == "error")  // PHP-k error mezua bidali badu
            {
                alert(response.msg); // mezua inprimatu
            } else {
                // bestela zerrenda batean sartuko dira datu horiek idContainerGet barruan
                document.getElementById('idContainerGet').innerHTML = "<ul id='idIruzkinak'></ul>";
                for (var i = 0; i < response.data.length; i++)
                {
                    document.getElementById('idIruzkinak').innerHTML += "<li>" + response.data[i].izena + ": " + response.data[i].testua + "</li>";
                }
            }
        },
        error: function (xhr) {
            alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
        }
    });
}

function insert()
{
    if (erabiltzaileId == 0)
    {
        alert("Lehenengo saioa hasi");
        return;
    }

    // Erabiltzaileak sartutako datuak irakurri
    var testua = document.getElementById('inTestua').value;

    // JSON bezala enpaketatu irakurritakoa
    var paramData = {
        'erabiltzaile_id': erabiltzaileId,
        'testua': testua
    };

    // Paketea bidali eta erantzun bat jaso
    $.ajax({
        url: "./PHP/insert/index.php",
        type: 'POST',
        dataType: 'json',
        data: { param: JSON.stringify(paramData) },
        success: function (response)
        {
            alert(response.msg);   // response aldagaian jaso dugu
            getAll();   // goiko kontenedorea refreskatuko da
        },
        error: function (xhr) {
            alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
        }
    });
}
