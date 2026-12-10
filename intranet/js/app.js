var erabiltzaileId = 0;

document.addEventListener("DOMContentLoaded", function (event) {
    document.getElementById('btnLogin').addEventListener('click', login);
    document.getElementById('btnInsert').addEventListener('click', insert);
})

function login()
{
    var erabiltzailea = document.getElementById('inErabiltzailea').value;
    var pasahitza = document.getElementById('inPasahitza').value;

    var paramData = {
        'erabiltzailea': erabiltzailea,
        'pasahitza': pasahitza
    };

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
                getAll();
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
        },
        error: function (xhr) {
            alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
        }
    });
}

function ezabatu(event)
{
    var paramData = {
        'id': event.target.getAttribute('data-id'),
        'erabiltzaile_id': erabiltzaileId
    };

    $.ajax({
        url: "./PHP/delete/index.php",
        type: 'POST',
        dataType: 'json',
        data: { param: JSON.stringify(paramData) },
        success: function (response)
        {
            alert(response.msg);
            getAll();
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

    var testua = document.getElementById('inTestua').value;

    var paramData = {
        'erabiltzaile_id': erabiltzaileId,
        'testua': testua
    };

    $.ajax({
        url: "./PHP/insert/index.php",
        type: 'POST',
        dataType: 'json',
        data: { param: JSON.stringify(paramData) },
        success: function (response)
        {
            alert(response.msg);
            getAll();
        },
        error: function (xhr) {
            alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
        }
    });
}
