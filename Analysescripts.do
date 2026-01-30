* ----------------------------------------------------
* 1. Datasets merging : PARTID B2 E6 and mar_type imported from the female ego dataset to alter dataset.
* ----------------------------------------------------

use "C:\Users\LENOVO\Desktop\DRE\TIPPING POINT\LAST\LAST LAST\Ego data - Copie.dta" 
sort PARTID
use "C:\Users\LENOVO\Desktop\DRE\TIPPING POINT\LAST\LAST LAST\Dyads - Copie.dta", clear
sort PARTID
merge m:1 PARTID using "C:\Users\LENOVO\Desktop\DRE\TIPPING POINT\LAST\LAST LAST\Ego data - Copie.dta"
ta _merge
keep if _merge==3
drop _merge
* ----------------------------------------------------
* 1. copy of husband’s age (B2) from the female ego dataset to alter age if the alter is spouse.
* ----------------------------------------------------
ta A1Q1_C6
replace A1Q1_C6= B2 if A1Q1_C6==. & spouse==1
ta A1Q1_C6

///IT'S OKAY
* ----------------------------------------------------
* 1. Copy of alter number of children (female ego’s number of children--E6) if the alter is spouse (spouse==1) and it's a monogamous relationship (martype==2)
* ----------------------------------------------------
replace A1Q1_C8= E6 if mar_type ==2 & spouse==1
ta mar_type
ta A1Q1_C8
ta mar_type, nol
ta mar_type, mi

//ONLY 21 OBSERVATIONS HAVE BEEN MODIFIED. IHIS MEANS THAT ONLY 21 CASES OUT OF 249 met the condition : mar_type ==2 & spouse==1. Now THE question is, how should we do with the other cases (228 cases)?. 



use "C:\Users\LENOVO\Desktop\DRE\TIPPING POINT\LAST\Ego data -martype.dta", clear
sort PARTID
use "C:\Users\LENOVO\Desktop\DRE\TIPPING POINT\LAST\Dyads last.dta", clear
sort PARTID
merge m:1 PARTID using "C:\Users\LENOVO\Desktop\DRE\TIPPING POINT\LAST\Ego data -martype.dta"
ta A1Q1_C8a
ta A1Q1_C8


* ----------------------------------------------------
* 1. CHARGEMENT ET PRÉPARATION DE LA BASE PRINCIPALE (GROUPE)
* ----------------------------------------------------

* Charger la base de données qui recevra la nouvelle variable (base 'groupe').
use "chemin/vers/votre/base_groupe.dta", clear

* S'assurer que la base principale est triée par la variable clé.
sort id_individu


* ----------------------------------------------------
* 2. EXÉCUTION DE LA COMMANDE MERGE 1:M
* ----------------------------------------------------

* '1:m' car 1 individu dans 'indiv' correspond à m observations dans 'groupe'.
* 'keepusing(A1)' assure que seule la variable A1 est importée.
merge 1:m id_individu using "chemin/vers/votre/base_indiv.dta"


* ----------------------------------------------------
* 3. VÉRIFICATION DU RÉSULTAT DE LA FUSION
* ----------------------------------------------------

* Afficher la distribution de la variable de statut de fusion créée automatiquement par Stata.
tab _merge

* Codes attendus :
* '3 (matched)' : Observations pour lesquelles A1 a été importée avec succès.
* '1 (master only)' : Observations dans 'groupe' qui n'ont pas d'identifiant correspondant dans 'indiv'.
* '2 (using only)' : Devrait être vide (0) car l'option 'keepusing' empêche l'importation de lignes entières non appariées de la base 'indiv'.

* Examiner quelques cas de lignes non appariées (si vous avez des '1')
* list id_individu A1 if _merge == 1 in 1/10


* ----------------------------------------------------
* 4. NETTOYAGE ET SAUVEGARDE
* ----------------------------------------------------

* Supprimer la variable de statut temporaire.
drop _merge

* Sauvegarder la nouvelle base de données fusionnée.
save "chemin/vers/votre/base_groupe_fusionnee.dta", replace



// Chargez la base de données groupe
use "chemin/vers/votre/base_groupe.dta", clear

// ⚠️ Filtrer la base principale (master) pour ne garder que A2 = 777
keep if A2 == 777

// Triez par l'identifiant (supposé s'appeler ID)
sort ID

// Chargez la base secondaire
use "chemin/vers/votre/base_individu.dta", clear

// Conservez uniquement A1 et l'identifiant
keep ID A1

// Triez par l'identifiant (crucial pour le merge)
sort ID

// Enregistrez cette base pour la fusion
save "base_individu_pour_merge.dta", replace

// Fusionnez avec la base individu pour ajouter A1
// Nous utilisons 1:1 car les ID sont les mêmes dans les deux bases
merge 1:1 ID using "base_individu_pour_merge.dta"

tab _merge

// Nettoyage final
drop _merge
!erase "base_individu_pour_merge.dta"


*******************************************
******************************
**********************************
*******************************
* Étape 1 : Charger la base des individus
use "chemin/vers/votre/base_individu.dta", clear

* Calculer la moyenne de A1 au niveau de l'ID du groupe
collapse (mean) A1_moyenne=A1, by(ID)

* Trier par l'identifiant
sort ID

* Enregistrer la nouvelle base agrégée
save "base_individu_aggregee.dta", replace
























use "C:\Users\LENOVO\Desktop\DRE\TIPPING POINT\Ego last.dta" 
tab1 B1 E6 degree spouse asset work depvar school
recode spouse (.=0)
ta spouse
drop if B1==.
drop if E6==.
drop if work ==.
tab1 B1 E6 degree spouse asset work depvar school

recode B1 (20=19)
gen depvarr=depvar
recode depvarr (1/3=0) (998=1)
ta depvarr
ttest B1, by(depvarr)
ttest  E6, by(depvarr)
ttest  degree , by(depvarr)
ttest  asset , by(depvarr)

prtest  work == depvarr
prtest  spouse == depvarr

drop if  depvar == 998
tab1 B1 E6 degree spouse asset work depvar school



**************************************************************************************
****************///EGO DATASET/////***************************************************
**************************************************************************************
**************************************************************************************
keep PARTID vil ENUMID depvar asset degree B1 E6 B6_1 B6_2 B6_3 B11_1 B11_2 B11_3 B11_4 B11_5 B11_997 B11_999 B11OTH spouse

tab1 B1 E6 degree spouse asset work depvar school
///Outcome variable coded as 2 and 3 being pro delaying first birth.
gen depvar= N3
ta depvar
recode depvar(2 3=1) (1=0) (998=9),gen(depvar23)

recode depvar(2 3=1) (1=0),gen(depvar23)

///variable age of ego
ta B1
gen age=B1
recode age (20=19)
recode B1 (.=777)

///variable work status of ego
ta work

recode work(.=777)

///variable education status of ego
tab1 B6_1 B6_2 B6_3
drop school
gen school=.
replace school =0 if  B6_3==1
replace school =1 if  B6_2==1
replace school =2 if  B6_1==1
replace school=3 if B6_1==1 & B6_2==1
tab school 

///variable number of children ever born of ego
ta E6
gen child=E6
recode child (3 4=2)
ta child
recode E6(.=777)


///variable household asset
tab asset 

///variable degree
tab degree
///variable weither spouse is alter or not
ta spouse
recode spouse(.=777)




************************************************************************
****************///DYADIC DATA/////*************************************
************************************************************************
************************************************************************
keep PARTID A1Q1_C2 A1Q1_C6 A1Q1_C8 A1Q1_C10 A1Q1_C12 A1Q1_C14
tab1 A1Q1_C2 A1Q1_C10 A1Q1_C12 A1Q1_C14 ageAlter child

///variable alter' sex
gen sexalt=A1Q1_C2
/////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////
////C10: On a scale of 1 to 6, with 6 "Extremely influential" to 1 "Not influential at all."
ta A1Q1_C10 


//////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////
//Age of alter: A1Q1_C6
Age-groups of alters
recode A1Q1_C6 (13/19=1) (20/24=2) (25/29=3) (30/34=4) (35/39=5) (40/44=6)(45/49=7)(50/54=8)(55/59=9)(55/59=10) (60/100=11),gen (ageAlter)
recode A1Q1_C6 (.=777)

/////number of children ever born of alter//////////////////////////////////////////////////////////////////////////////////
///C8. 
tab A1Q1_C8
recode A1Q1_C8 (0=0) (1=1) (2=2) (3/5=3) (6/10=4) (11/30=5),gen (child) 
recode A1Q1_C8 (.=777)

ta child

//////////////////////////////////////////////////////////////////////////////
//C12:To the best of your knowledge, has [ALTER] used any method with his wife to delay or prevent pregnancy? 
tab A1Q1_C12
recode A1Q1_C12 (.=777)


//////////////////////////////////////////////////////////////////////////////
////C14: Does [ALTER] think that men have the right to prevent their wives from delaying or preventing pregnancy if they don't want them to? 
/////////////////////////////////////////////////////////////////////////////
tab A1Q1_C14

///variable tie strength
ta tie_strength



**************************************************************************************
****************///DYADS LAST DATASET/////***************************************************
**************************************************************************************
**************************************************************************************
tab1 A1Q1_C10 A1Q1_C12 A1Q1_C14 A1Q1_C6 A1Q1_C8 ///

tab1 A1Q1_C2 A1Q1_C10 A1Q1_C12 A1Q1_C14 
drop if A1Q1_C10 ==999
recode A1Q1_C12 (.=0)
drop if A1Q1_C12 ==999
drop if A1Q1_C14 ==999
drop if ageAlter ==999
*******Alter age*********************************
drop if A1Q1_C6 ==999 
replace A1Q1_C6=18 if A1Q1_C7==2
replace A1Q1_C6=21 if A1Q1_C7==3
replace A1Q1_C6=26 if A1Q1_C7==4
replace A1Q1_C6=32 if A1Q1_C7==5
replace A1Q1_C6=38 if A1Q1_C7==6
replace A1Q1_C6=46 if A1Q1_C7==7

**************************************************
replace A1Q1_C6=46 if A1Q1_C6==998

********Alter number of children ever born********
drop if A1Q1_C8 ==999
replace A1Q1_C8=19 if A1Q1_C8==998

ta tie_strength















