// Importation de  la bibliothèque Flutter
import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

// Écran d'inscription.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  // Cette méthode associe l'écran à son état.
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

// StatefulWidget permet de modifier l'interface pendant son utilisation
class _SignUpScreenState extends State<SignUpScreen> {
  // Creation d'une cle globale qui permet de contréler et de valider le formulaire
  final _formKey = GlobalKey<FormState>();
  // Création d'un contrôleur pour récupérer le texte saisi dans le champ prénom
  final _prenomController = TextEditingController();
  // Création d'un contrôleur pour récupérer le texte saisi dans le champ nom
  final _nomController = TextEditingController();
  // Création d'un contrôleur pour récupérer l'adresse email saisie
  final _emailController = TextEditingController();
  // Création d'un contrôleur pour récupérer le mot de passe saisi
  final _passwordController = TextEditingController();
  // Création d'un contrôleur pour récupérer le mot de passe de confirmation
  final _confirmController = TextEditingController();
  // Variable booléenne qui permet de masquer ou d'afficher le mot de passe
  bool _masquerMdp = true;
  // Variable booléenne qui permet de masquer ou d'afficher la confirmation du mot de passe
  bool _masquerConfirm = true;
  // Variable qui indique si l'inscription est en cours
  bool _chargement = false;

  // Fonction asynchrone qui permet de gérer l'inscription de l'utilisateur
  Future<void> _sInscrire() async {
    final l10n = AppLocalizations.of(context)!;
    // Vérifie si tous les champs du formulaire respectent les conditions de validation
    if (!_formKey.currentState!.validate()) return;
    // setState permet de modifier une variable et de reconstruire l'interface
    // Ici, on active le chargement.
    setState(() => _chargement = true);
    var compteCree = false;
    final authService = AuthService();
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      await authService.register(
        prenom: _prenomController.text.trim(),
        nom: _nomController.text.trim(),
        email: email,
        password: password,
      );
      compteCree = true;
      await authService.login(email: email, password: password);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.welcomeNewAccount(_prenomController.text.trim())),
        ),
      );
      Navigator.of(context).pushNamedAndRemoveUntil('/contacts', (_) => false);
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            compteCree ? l10n.registrationLoginFailed(message) : message,
          ),
        ),
      );
      if (compteCree) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  // Annotation qui indique que cette méthode remplace une méthode héritée.
  @override
  // Méthode build responsable de construire et d'afficher l'interface graphique.
  // context contient les informations sur la position du widget dans l'application.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Scaffold fournit la structure principale de la page.
    // Il contient notamment la barre supérieure et le corps de la page.
    return Scaffold(
      // Permet au contenu de passer derrière la barre AppBar.
      extendBodyBehindAppBar: true,
      // Création de la barre supérieure de l'application.
      appBar: AppBar(
        // Rend le fond de la barre transparent.
        backgroundColor: Colors.transparent,
        // Supprime l'ombre de la barre supérieure.
        elevation: 0,
        // Définit la couleur des éléments de la barre, notamment la flèche retour.
        foregroundColor: Colors.white,
      ),
      // Container permet de créer un conteneur qui englobe le contenu de la page.
      body: Container(
        // decoration permet de personnaliser l'apparence du conteneur.
        decoration: const BoxDecoration(
          // LinearGradient permet de créer un dégradé de couleurs.
          gradient: LinearGradient(
            // Définit le point de départ du dégradé en haut à gauche.
            begin: Alignment.topLeft,
            // Définit le point d'arrivée du dégradé en bas à droite.
            end: Alignment.bottomRight,
            // Définit les deux couleurs utilisées dans le dégradé.
            colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          ),
        ),
        // SafeArea évite que le contenu soit caché par les éléments du téléphone.
        child: SafeArea(
          // Center permet de centrer le contenu horizontalement.
          child: Center(
            // SingleChildScrollView permet de faire défiler la page si son contenu dépasse l'écran.
            child: SingleChildScrollView(
              // Définit les marges intérieures : gauche, haut, droite et bas.
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
              // Column organise les widgets verticalement, les uns sous les autres.
              child: Column(
                // Liste des éléments graphiques qui composent la page.
                children: [
                  // Affiche une icône représentant l'ajout d'un utilisateur.
                  // size définit sa taille et color définit sa couleur.
                  const Icon(
                    Icons.person_add_alt_1,
                    size: 64,
                    color: Colors.white,
                  ),
                  // Ajoute un espace vertical de 12 pixels logiques.
                  const SizedBox(height: 12),
                  // Affiche le titre de la page
                  Text(
                    l10n.signupTitle,
                    // Définit le style du texte
                    style: TextStyle(
                      // Définit la taille du texte à 28
                      fontSize: 28,
                      // Met le texte en gras.
                      fontWeight: FontWeight.bold,
                      // Définit la couleur du texte en blanc.
                      color: Colors.white,
                    ),
                  ),
                  // Ajoute un espace vertical de 24.
                  const SizedBox(height: 24),
                  // Card crée une carte qui contient le formulaire d'inscription.
                  Card(
                    // Définit l'intensité de l'ombre de la carte.
                    elevation: 8,
                    // shape permet de personnaliser la forme de la carte.
                    shape: RoundedRectangleBorder(
                      // Arrondit les coins de la carte avec un rayon de 24.
                      borderRadius: BorderRadius.circular(24),
                    ),
                    // Padding ajoute un espace intérieur autour du contenu de la carte.
                    child: Padding(
                      // Définit une marge intérieure de 24 sur tous les côtés.
                      padding: const EdgeInsets.all(24),
                      // Form regroupe les champs et permet de gérer leur validation.
                      child: Form(
                        // Associe le formulaire à la clé créée précédemment.
                        key: _formKey,
                        // Column organise les champs du formulaire verticalement.
                        child: Column(
                          // Liste des champs et des boutons du formulaire.
                          children: [
                            // prenom
                            // TextFormField permet à l'utilisateur de saisir son prénom.
                            TextFormField(
                              // Relie le champ au contrôleur du prénom pour récupérer sa valeur.
                              controller: _prenomController,
                              // Définit le texte indicatif et l'icône du champ.
                              decoration: _styleChamp(
                                l10n.firstName,
                                Icons.person_outline,
                              ),
                              // validator vérifie si le prénom est valide.
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  // Affiche ce message si le champ est vide.
                                  ? l10n.firstNameRequired
                                  // Retourne null si le prénom est valide.
                                  : null,
                            ),
                            // Ajoute un espace vertical de 14 entre les champs.
                            const SizedBox(height: 14),
                            // nom
                            // TextFormField permet à l'utilisateur de saisir son nom.
                            TextFormField(
                              // Relie le champ au contrôleur du nom.
                              controller: _nomController,
                              // Définit le label et l'icône du champ nom.
                              decoration: _styleChamp(
                                l10n.lastName,
                                Icons.badge_outlined,
                              ),
                              // Vérifie que le nom n'est pas vide.
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  // Message affiché si le nom est vide.
                                  ? l10n.lastNameRequired
                                  // Retourne null si le nom est valide.
                                  : null,
                            ),
                            // Ajoute un espace vertical de 14.
                            const SizedBox(height: 14),
                            //  email
                            // TextFormField permet à l'utilisateur de saisir son adresse email.
                            TextFormField(
                              // Relie le champ au contrôleur de l'email.
                              controller: _emailController,
                              // Affiche un clavier adapté à la saisie d'une adresse email.
                              keyboardType: TextInputType.emailAddress,
                              // Définit le label Email et son icône.
                              decoration: _styleChamp(
                                l10n.email,
                                Icons.email_outlined,
                              ),
                              // validator permet de contrôler la validité de l'adresse email.
                              validator: (v) {
                                // Vérifie si l'email est null ou vide après suppression des espaces.
                                if (v == null || v.trim().isEmpty) {
                                  // Affiche un message si l'utilisateur n'a pas saisi son email.
                                  return l10n.emailRequired;
                                }
                                // Vérifie si l'email contient le caractère @.
                                if (!v.contains('@')) return l10n.invalidEmail;
                                // Retourne null si les conditions précédentes sont respectées.
                                return null;
                              },
                            ),
                            // Ajoute un espace vertical de 14.
                            const SizedBox(height: 14),
                            //MDP
                            // TextFormField permet à l'utilisateur de saisir son mot de passe.
                            TextFormField(
                              // Relie le champ au contrôleur du mot de passe.
                              controller: _passwordController,
                              // Contrôle la visibilité du mot de passe.
                              // true : mot de passe masqué ; false : mot de passe visible.
                              obscureText: _masquerMdp,
                              // Définit l'apparence du champ mot de passe.
                              decoration:
                                  _styleChamp(l10n.password, Icons.lock_outline)
                                  // copyWith permet de modifier ou d'ajouter une propriété à la décoration existante.
                                  .copyWith(
                                    // Ajoute une icône à droite du champ.
                                    suffixIcon: IconButton(
                                      // Affiche l'icône selon l'état de visibilité du mot de passe.
                                      // Si le mot de passe est masqué, affiche l'œil barré.
                                      // Sinon, affiche l'œil normal.
                                      icon: Icon(
                                        _masquerMdp
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                      // Action exécutée lorsque l'utilisateur clique sur l'icône.
                                      onPressed: () =>
                                          // Modifie l'état de visibilité du mot de passe.
                                          // ! inverse la valeur : true devient false et inversement.
                                          setState(
                                            () => _masquerMdp = !_masquerMdp,
                                          ),
                                    ),
                                  ),
                              // Vérifie que le mot de passe respecte les conditions demandées.
                              validator: (v) {
                                // Vérifie si le mot de passe est null ou vide.
                                if (v == null || v.isEmpty) {
                                  // Affiche un message si aucun mot de passe n'est saisi.
                                  return l10n.passwordRequired;
                                }
                                // Vérifie que le mot de passe contient au moins 6 caractères.
                                if (v.length < 6) {
                                  return l10n.passwordMinLength;
                                }
                                // Retourne null si le mot de passe est valide.
                                return null;
                              },
                            ),
                            // Ajoute un espace vertical de 14.
                            const SizedBox(height: 14),
                            // confirmation de MDP
                            // TextFormField permet de saisir une deuxième fois le mot de passe.
                            TextFormField(
                              // Relie le champ au contrôleur de confirmation.
                              controller: _confirmController,
                              // Masque ou affiche le texte selon la valeur de _masquerConfirm.
                              obscureText: _masquerConfirm,
                              // Définit le label et l'icône du champ de confirmation.
                              decoration:
                                  _styleChamp(
                                    l10n.confirmPassword,
                                    Icons.lock_reset,
                                  )
                                  // Ajoute une icône à droite du champ sans supprimer les autres propriétés.
                                  .copyWith(
                                    // Ajoute un bouton pour afficher ou masquer la confirmation.
                                    suffixIcon: IconButton(
                                      // Affiche l'icône de visibilité selon l'état de _masquerConfirm.
                                      icon: Icon(
                                        _masquerConfirm
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                      // Action exécutée lorsque l'utilisateur clique sur l'icône.
                                      onPressed: () => setState(
                                        // Inverse la valeur de _masquerConfirm.
                                        // Permet de passer du mode masqué au mode visible et inversement.
                                        () =>
                                            _masquerConfirm = !_masquerConfirm,
                                      ),
                                    ),
                                  ),
                              // Vérifie que le mot de passe de confirmation correspond au premier.
                              validator: (v) {
                                // Compare la valeur saisie avec le mot de passe initial.
                                if (v != _passwordController.text) {
                                  // Affiche un message si les deux mots de passe sont différents.
                                  return l10n.passwordsMismatch;
                                }
                                // Retourne null si les deux mots de passe correspondent.
                                return null;
                              },
                            ),
                            // Ajoute un espace vertical de 24 avant le bouton.
                            const SizedBox(height: 24),
                            // SizedBox permet de définir les dimensions du bouton.
                            SizedBox(
                              // Le bouton occupe toute la largeur disponible.
                              width: double.infinity,
                              // Définit la hauteur du bouton à 50.
                              height: 50,
                              // ElevatedButton crée un bouton avec un effet de relief.
                              child: ElevatedButton(
                                // Si le chargement est en cours, le bouton est désactivé.
                                // Sinon, un clic appelle la fonction _sInscrire.
                                onPressed: _chargement ? null : _sInscrire,
                                // style permet de personnaliser l'apparence du bouton.
                                style: ElevatedButton.styleFrom(
                                  // Définit la couleur de fond du bouton.
                                  backgroundColor: const Color(0xFF4F46E5),
                                  // Définit la couleur du texte et des icônes du bouton.
                                  foregroundColor: Colors.white,
                                  // Définit la forme du bouton avec des coins arrondis.
                                  shape: RoundedRectangleBorder(
                                    // Définit le rayon des coins à 14.
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                // child définit le contenu affiché à l'intérieur du bouton.
                                child: _chargement
                                    // Si _chargement est true, affiche un indicateur de chargement.
                                    ? const SizedBox(
                                        // Définit la hauteur de l'indicateur.
                                        height: 22,
                                        // Définit la largeur de l'indicateur.
                                        width: 22,
                                        // CircularProgressIndicator affiche un cercle de chargement animé.
                                        child: CircularProgressIndicator(
                                          // Définit l'épaisseur du cercle à 2.5.
                                          strokeWidth: 2.5,
                                          // Définit la couleur du cercle en blanc.
                                          color: Colors.white,
                                        ),
                                      )
                                    // Si _chargement est false, affiche le texte S'inscrire.
                                    : Text(
                                        l10n.signUp,
                                        // Définit la taille du texte à 16.
                                        style: TextStyle(fontSize: 16),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Ajoute un espace vertical de 12 après la carte.
                  const SizedBox(height: 12),
                  // TextButton crée un bouton textuel sans fond coloré.
                  TextButton(
                    // Lorsque l'utilisateur clique, Navigator.pop retourne à la page précédente.
                    onPressed: () => Navigator.pop(context),
                    // Texte affiché sur le bouton.
                    child: Text(
                      l10n.alreadyAccount,
                      // Définit la couleur du texte en blanc.
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Cette fonction permet de créer une décoration commune pour tous les champs.
  // Elle reçoit deux paramètres :
  // label : le texte indicatif du champ.
  InputDecoration _styleChamp(String label, IconData icone) {
    // Retourne un objet InputDecoration qui définit l'apparence du champ.
    return InputDecoration(
      // Définit le texte indicatif du champ (Prénom, Nom, Email, etc.).
      labelText: label,
      // Affiche l'icône à gauche du champ.
      prefixIcon: Icon(icone),
      // Active le remplissage du fond du champ.
      filled: true,
      // Définit la couleur de fond du champ en gris clair.
      fillColor: Colors.grey.shade100,
      // Définit le style de la bordure du champ.
      border: OutlineInputBorder(
        // Arrondit les coins du champ avec un rayon de 14.
        borderRadius: BorderRadius.circular(14),
        // Supprime la bordure visible.
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _nomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }
}
