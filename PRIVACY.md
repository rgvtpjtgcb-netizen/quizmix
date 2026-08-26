# Personvernerklæring for Quizmix-Challenge

Sist oppdatert: 26. august 2026

Quizmix-Challenge respekterer brukernes personvern. Denne personvernerklæringen beskriver hvilke opplysninger appen bruker, hvordan de behandles og hvorfor de er nødvendige.

## 1. Opplysninger som lagres lokalt

Quizmix-Challenge lagrer enkelte opplysninger lokalt på brukerens enhet for at funksjonene i appen skal fungere.

Dette kan blant annet omfatte:

- språk og innstillinger
- profil og avatar
- spillprogresjon
- XP og nivå
- coins og andre spillverdier
- achievements
- quizhistorikk og statistikk
- egendefinerte spørsmål
- daglige utfordringer og belønninger
- visuelle innstillinger som bakgrunn og rammer

Disse opplysningene lagres lokalt på enheten ved hjelp av Flutter `SharedPreferences`.

## 2. Online-spilling

Når brukeren velger å bruke online-funksjonene i Quizmix-Challenge, sendes nødvendige spilldata til Google Firebase Cloud Firestore.

Dette kan blant annet omfatte:

- spiller-ID
- valgt spillernavn
- valgt avatar
- XP og nivå
- poengsum
- klar-status
- spillstatus
- fremdrift i en pågående quiz
- romkode
- valgt kategori og spillmodus
- informasjon som er nødvendig for å synkronisere spørsmål og resultater mellom spillerne

Opplysningene brukes for å opprette spillrom, koble sammen spillere og holde spillet synkronisert.

Quizmix-Challenge bruker for øyeblikket ikke Firebase Authentication til å opprette personlige brukerkontoer.

## 3. Oppdateringssystem

Quizmix-Challenge bruker Firebase Cloud Firestore til å kontrollere om en nyere versjon av appen er tilgjengelig.

Android-versjoner kan lastes ned fra GitHub Releases.

Oppdateringssystemet bruker blant annet informasjon om:

- siste tilgjengelige appversjon
- minimum støttet versjon
- nedlastingsadresse
- oppdateringsmelding

## 4. Analyse og reklame

Quizmix-Challenge har støtte for Google AdMob gjennom Google Mobile Ads SDK.

Under utvikling og testing brukes kun Googles offisielle testannonser. Produksjonsannonser er ikke aktivert ennå.

Før ekte annonser aktiveres vil nødvendige løsninger for personvern, samtykke og annonseinnstillinger bli konfigurert.

Google AdMob kan behandle tekniske opplysninger for å levere og måle annonser. Hvordan dette skjer avhenger blant annet av brukerens samtykke og annonseinnstillinger.

## 5. Tredjepartstjenester



Quizmix-Challenge bruker tjenester fra:

- Google AdMob / Google Mobile Ads
- Google Firebase / Cloud Firestore
- GitHub Releases for distribusjon av Android-oppdateringer

Disse tjenestene kan behandle tekniske opplysninger i forbindelse med levering, sikkerhet og drift av tjenestene i henhold til sine egne personvernvilkår.

## 6. Deling av opplysninger

Quizmix-Challenge selger ikke personopplysninger til tredjeparter.

Data som brukes i online-spilling behandles gjennom Firebase for å levere funksjonene i appen.

Andre spillere i samme spillrom kan se informasjon som er nødvendig for spillet, for eksempel spillernavn, avatar, poengsum og spillstatus.

## 7. Barn

Quizmix-Challenge kan brukes av både voksne og yngre brukere.

Brukere bør unngå å bruke fullt navn, e-postadresse, telefonnummer eller andre personlige opplysninger som spillernavn i online-spilling.

Dersom appen senere får annonser eller andre tjenester rettet mot barn, vil nødvendige personvern- og samtykkeløsninger bli implementert før offentlig lansering.

## 8. Sletting av data

Lokalt lagrede opplysninger kan normalt fjernes ved å slette appdata eller avinstallere Quizmix-Challenge.

Online-spillrom kan bli slettet når de ikke lenger brukes. Appen har også funksjonalitet for å fjerne spillere og spillrom fra Firestore.

## 9. Sikkerhet

Quizmix-Challenge bruker Firebase for online-funksjoner. Private Firebase-administrasjonsnøkler og andre hemmelige utviklernøkler skal ikke distribueres sammen med appen eller lagres offentlig i prosjektets Git-repository.

## 10. Endringer

Denne personvernerklæringen kan bli oppdatert når Quizmix-Challenge får nye funksjoner eller bruker nye tjenester.

Den nyeste versjonen av personvernerklæringen skal gjøres tilgjengelig sammen med appen eller gjennom prosjektets offisielle publiseringskanal.

## 11. Kontakt

Spørsmål om personvern eller Quizmix-Challenge kan sendes til:

ohrberg88@hotmail.com