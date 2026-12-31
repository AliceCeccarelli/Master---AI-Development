#import lib
#uso di datetime che rispecchia ISODate nella shell di MongoDb
from datetime import datetime, timezone

from pymongo import MongoClient

# si hanno i ricoveri all'interno dei documenti dei pazienti perchè se no sarebbe necessario creare una chiave di collegamento tra le due collezioni
# dovendo così poi, nel caso di necessità di lavorare con entrambe le collection, creare query più complesse e lavorare con dati incrociati


client = MongoClient('localhost', 27017)

#ottenere la lista dei database presenti
dbs = client.list_database_names()
print("db disponibili: ", dbs)

#creazione db "cartelle_cliniche"
db_cartelle_cliniche = client["cartelle_cliniche"]
print("db cartelle cliniche: ", db_cartelle_cliniche)

#creazione collezione
pazienti = db_cartelle_cliniche["pazienti"]

#se esiste già la collezione faccio una pulizia iniziale
pazienti.delete_many({})

#inserimento casi d'uso
db_cartelle_cliniche.pazienti.insert_many([
    {
        "nome": "Paziente Uno",
        "ricoveri": [
            {
                "data": datetime(2020, 10, 10, 10, 0, tzinfo=timezone.utc),
                "diagnosi": "Polmonite",
                "anamnesi": "Tosse e febbre",
                "prognosi": "Buona",
                "data_dimissione": datetime(2020, 10, 17, 10, 0, tzinfo=timezone.utc)
            },
            {
                "data": datetime(2022, 6, 15, 9, 0, tzinfo=timezone.utc),
                "diagnosi": "Bronchite",
                "anamnesi": "Difficolta respiratoria",
                "prognosi": "Favorevole",
                "data_dimissione": datetime(2022, 6, 18, 10, 0, tzinfo=timezone.utc)
            }
        ]
    },
    {
        "nome": "Paziente Due",
        "ricoveri": [
            {
                "data": datetime(2021, 2, 5, 8, 0, tzinfo=timezone.utc),
                "diagnosi": "Appendicite",
                "anamnesi": "Dolore addominale",
                "prognosi": "Buona dopo intervento",
                "data_dimissione": datetime(2021, 2, 15, 10, 0, tzinfo=timezone.utc)
            },
            {
                "data": datetime(2025, 9, 10, 11, 0, tzinfo=timezone.utc),
                "diagnosi": "Gastroenterite",
                "anamnesi": "Nausea e vomito",
                "prognosi": "Favorevole",
                "data_dimissione": datetime(2025, 9, 13, 10, 0, tzinfo=timezone.utc)
            }
        ]
    },
    {
        "nome": "Paziente Tre",
        "ricoveri": [
            {
                "data": datetime(2024, 3, 12, 10, 0, tzinfo=timezone.utc),
                "diagnosi": "Frattura femore",
                "anamnesi": "Caduta scale",
                "prognosi": "Favorevole",
                "data_dimissione": datetime(2024, 3, 22, 10, 0, tzinfo=timezone.utc)
            },
            {
                "data": datetime(2025, 11, 8, 9, 0, tzinfo=timezone.utc),
                "diagnosi": "Cistite",
                "anamnesi": "Dolore durante la minzione",
                "prognosi": "Buona",
                "data_dimissione": datetime(2025, 11, 10, 10, 0, tzinfo=timezone.utc)
            }
        ]
    },
    {
        "nome": "Paziente Quattro",
        "ricoveri": [
            {
                "data": datetime(2023, 4, 3, 8, 0, tzinfo=timezone.utc),
                "diagnosi": "Anemia",
                "anamnesi": "Stanchezza persistente e debolezza",
                "prognosi": "Favorevole",
                "data_dimissione": datetime(2023, 4, 5, 10, 0, tzinfo=timezone.utc)
            },
            {
                "data": datetime(2026, 1, 15, 10, 0, tzinfo=timezone.utc),
                "diagnosi": "Cistite",
                "anamnesi": "Dolore durante la minzione",
                "prognosi": "Buona",
                "data_dimissione": datetime(2026, 1, 17, 10, 0, tzinfo=timezone.utc)
            }
        ]
    },
    {
        "nome": "Paziente Cinque",
        "ricoveri": [
            {
                "data": datetime(2022, 5, 7, 9, 0, tzinfo=timezone.utc),
                "diagnosi": "Bronchite",
                "anamnesi": "Difficoltà respiratoria",
                "prognosi": "Da monitorare",
                "data_dimissione": datetime(2022, 5, 14, 10, 0, tzinfo=timezone.utc)
            },
            {
                "data": datetime(2025, 12, 2, 8, 0, tzinfo=timezone.utc),
                "diagnosi": "Appendicite",
                "anamnesi": "Crampi addominali",
                "prognosi": "Discreta dopo intervento",
                "data_dimissione": datetime(2025, 12, 9, 10, 0, tzinfo=timezone.utc)
            }
        ]
    }
])

#analisi delle degeneze

#operazione di aggregazione:
# - separo i ricoveri con l'uso di #unwind
# - uso "divide" per convertire in giorni
# - uso "subtract" per la differenza tra data e data_dimissione per trovare il numero di giorni
dettagli_ricovero = pazienti.aggregate([ 
                            {
                                "$unwind": "$ricoveri"
                            },
                            {
                                "$project": {
                                    "_id": 0, # non mostrare id
                                    "nome": 1, # mostra nome
                                    "data": {
                                        # mostrare la data nel formato corretto
                                        "$dateToString": {
                                            "format": "%d/%m/%Y",
                                            "date": "$ricoveri.data"
                                        }
                                    },
                                    "data_dimissione": {
                                        "$dateToString": {
                                            "format": "%d/%m/%Y",
                                            "date": "$ricoveri.data_dimissione"
                                        }
                                    },
                                    "giorni_ricovero": {
                                        #conversione in giorni
                                        "$divide": [
                                            {
                                            "$subtract": [
                                                "$ricoveri.data_dimissione", "$ricoveri.data"
                                            ]},
                                            86400000
                                        ]
                                    }
                                }
                            }
                        ])

#visualizzazione risultato: vedo i giorni di degenza di ogni ricovero
for ricovero in dettagli_ricovero:
    print(ricovero)


media_generale_giorni_ricovero = pazienti.aggregate([ 
                            {
                                "$unwind": "$ricoveri"
                            },
                            {
                                "$project": {
                                    "giorni_ricovero": {
                                        "$divide": [
                                            {
                                            "$subtract": [
                                                "$ricoveri.data_dimissione", "$ricoveri.data"
                                            ]},
                                            86400000
                                        ]
                                    }
                                }
                            },
                            {
                                #calcolo media ricoveri generale -> id None per avere un raggruppamento generico
                                "$group": {
                                    "_id": None,
                                    "media_giorni_ricovero": {
                                        "$avg": "$giorni_ricovero"
                                    }
                                }
                            }
                        ])

#recupero il risultato e stampo media giorni ricovero arrotondato a 2 cifre decimali
risultato = list(media_generale_giorni_ricovero)
print(f'Giorni medi di ricovero dei pazienti: {risultato[0]["media_giorni_ricovero"]:.2f}  giorni')