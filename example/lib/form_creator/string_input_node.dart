import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wo_form/wo_form.dart';
import 'package:wo_form_example/utils/auto_fill_hints.dart';
import 'package:wo_form_example/utils/regex_pattern.dart';

WoFormNode createStringInputNode() => ValueBuilderNode(
      id: 'labelText-builder',
      path: './stringInput/uiSettings/labelText',
      builder: (value) {
        value as String?;
        return InputsNode(
          id: 'stringInput',
          exportSettings: const ExportSettings(
            metadata: {
              'runtimeType': 'string',
            },
          ),
          uiSettings: InputsNodeUiSettings(
            labelText: value ?? 'Saisie de texte',
            helperText: value == null ? null : 'Saisie de texte',
            childrenVisibility: ChildrenVisibility.whenAsked,
          ),
          children: [
            const StringInput(
              id: 'id',
              isRequired: true,
              uiSettings: StringInputUiSettings(
                labelText: 'Clef json',
                autofocus: WoFormAutofocus.ifEmpty,
              ),
            ),
            const StringInput(
              id: 'initialValue',
              uiSettings: StringInputUiSettings(
                labelText: 'Valeur par défaut',
              ),
            ),
            const BooleanInput(
              id: 'isRequired',
              uiSettings: BooleanInputUiSettings(
                labelText: 'Doit être renseigné',
                helperText: 'Un texte vide ne sera pas accepté.',
              ),
            ),
            SelectInput<RegexPattern?>(
              id: 'regexPattern',
              availibleValues: [null, ...RegexPattern.values],
              maxCount: 1,
              uiSettings: SelectInputUiSettings(
                labelText: 'Doit correspondre à',
                childrenVisibility: ChildrenVisibility.whenAsked,
                valueBuilder: (regex) => Text(
                  switch (regex) {
                    null => 'Peu importe',
                    RegexPattern.email => 'Une adresse mail',
                    RegexPattern.password => 'Un mot de passe',
                    RegexPattern.username => "Un nom d'utilisateur",
                  },
                ),
              ),
              toJsonT: (regex) => regex?.value,
            ),
            WoFormNode.pathBuilder(
              id: 'pathPuilder',
              builder: (path) => ValueListenerNode(
                id: 'regexPatternListener',
                path: WoFormValues.getAbsolutePath(
                  parentPath: path,
                  path: '../regexPattern',
                ),
                listener: (context, value) {
                  final regex = (value as List<RegexPattern?>?)?.firstOrNull;

                  context.read<WoFormValuesCubit>().onValueChanged(
                        path: WoFormValues.getAbsolutePath(
                          parentPath: path,
                          path: '../uiSettings/invalidRegexMessage',
                        ),
                        value: regex == null
                            ? null
                            : switch (regex) {
                                RegexPattern.email =>
                                  'Ne correspond pas à une adresse email',
                                RegexPattern.password => 'Trop faible',
                                RegexPattern.username =>
                                  "Ne correspond pas à un nom d'utilisateur",
                              },
                      );
                },
              ),
            ),
            InputsNode(
              id: 'uiSettings',
              uiSettings: const InputsNodeUiSettings(
                labelText: 'Interface',
                childrenVisibility: ChildrenVisibility.whenAsked,
              ),
              children: [
                const StringInput(
                  id: 'labelText',
                  uiSettings: StringInputUiSettings(
                    labelText: 'Titre (ceci est un titre)',
                  ),
                ),
                const StringInput(
                  id: 'helperText',
                  uiSettings: StringInputUiSettings(
                    labelText: 'Sous-titre',
                    helperText: '(ceci est un sous-titre)',
                  ),
                ),
                const StringInput(
                  id: 'hintText',
                  uiSettings: StringInputUiSettings(
                    labelText: 'Aide',
                    hintText: '(ceci est une aide)',
                  ),
                ),
                SelectInput<StringFieldAction?>(
                  id: 'action',
                  availibleValues: [null, ...StringFieldAction.values],
                  maxCount: 1,
                  uiSettings: SelectInputUiSettings(
                    labelText: 'Action spéciale (à droite)',
                    childrenVisibility: ChildrenVisibility.whenAsked,
                    valueBuilder: (value) => Text(
                      switch (value) {
                        null => 'Aucune',
                        StringFieldAction.clear => 'Tout effacer',
                        StringFieldAction.obscure => 'Cacher/Afficher le texte',
                      },
                    ),
                  ),
                ),
                const BooleanInput(
                  id: 'submitFormOnFieldSubmitted',
                  uiSettings: BooleanInputUiSettings(
                    labelText:
                        'Envoyer le formulaire quand le champ est validé',
                    helperText: "Par exemple, lorsque l'utilisateur presse "
                        '"Entrée".',
                  ),
                ),
                SelectInput<TextInputType>(
                  id: 'keyboardType',
                  availibleValues: TextInputType.values,
                  maxCount: 1,
                  uiSettings: SelectInputUiSettings(
                    labelText: 'Clavier optimisé pour écrire',
                    helperText: 'Seulement sur mobile.',
                    childrenVisibility: ChildrenVisibility.whenAsked,
                    valueBuilder: (value) => Text(
                      switch (value?.name) {
                        'text' => 'Du texte à une seule ligne',
                        'multiline' => 'Du texte à plusieurs lignes',
                        'number' => 'Un nombre',
                        'phone' => 'Un numéro de téléphone',
                        'datetime' => 'Une date',
                        'emailAddress' => 'Une adresse mail',
                        'url' => 'Une url',
                        'visiblePassword' => 'Un mot de passe',
                        'name' => "Le nom d'une personne",
                        'address' => 'Une adresse postale',
                        'none' => 'Ne pas afficher le clavier',
                        _ => 'Du texte',
                      },
                    ),
                    helpValueBuilder: (value) => switch (value.name) {
                      'datetime' => const Text(
                          'Sur Android, donne accès aux touches ":" et "-".',
                        ),
                      'emailAddress' => const Text(
                          'Donne accès aux touches "@" et ".".',
                        ),
                      'url' => const Text(
                          'Donne accès aux touches "/" et ".".',
                        ),
                      'visiblePassword' => const Text(
                          'Donne accès aux lettres et aux chiffres',
                        ),
                      _ => null,
                    },
                  ),
                  toJsonT: (value) => const TextInputTypeConverter()
                      .toJson(value as TextInputType?),
                ),
                const BooleanInput(
                  id: 'obscureText',
                  uiSettings: BooleanInputUiSettings(
                    labelText: 'Cacher le text ••••',
                  ),
                ),
                const BooleanInput(
                  id: 'autocorrect',
                  initialValue: true,
                  uiSettings: BooleanInputUiSettings(
                    labelText: 'Correction automatique',
                  ),
                ),
                SelectInput<String>(
                  id: 'autofillHints',
                  availibleValues: AutofillHintsX.all,
                  maxCount: null,
                  searchSettings: SearchSettings(
                    searchScore: (query, value) {
                      final clean = WoFormQuery.toQuery(value);
                      if (clean.startsWith(query.clean)) return 1;
                      if (clean.contains(query.clean)) return .5;
                      return 0;
                    },
                  ),
                  uiSettings: const SelectInputUiSettings(
                    labelText: 'Saisie automatique',
                  ),
                ),
                const BooleanInput(
                  id: 'autofocus',
                  uiSettings: BooleanInputUiSettings(
                    labelText: 'Auto-focus',
                  ),
                ),
                SelectInput<TextInputAction?>(
                  id: 'textInputAction',
                  availibleValues: [null, ...TextInputAction.values],
                  maxCount: 1,
                  uiSettings: SelectInputUiSettings(
                    labelText: "Bouton 'Entrée' (sur mobile)",
                    childrenVisibility: ChildrenVisibility.whenAsked,
                    valueBuilder: (value) => Text(value?.name ?? 'Défaut'),
                  ),
                ),
                SelectInput<TextCapitalization>(
                  id: 'textCapitalization',
                  initialValues: [TextCapitalization.sentences],
                  availibleValues: TextCapitalization.values,
                  maxCount: 1,
                  uiSettings: SelectInputUiSettings(
                    labelText: 'Mettre le clavier en majuscule',
                    childrenVisibility: ChildrenVisibility.whenAsked,
                    valueBuilder: (value) => Text(
                      switch (value) {
                        null || TextCapitalization.none => 'Jamais',
                        TextCapitalization.words => 'À chaque début de mot',
                        TextCapitalization.sentences =>
                          'À chaque début de phrase',
                        TextCapitalization.characters => 'À chaque caractère',
                      },
                    ),
                  ),
                ),
                const NumInput(
                  id: 'maxLines',
                  isRequired: true,
                  initialValue: 1,
                  uiSettings: NumInputUiSettings(
                    labelText: 'Nombre de lignes',
                    helperText:
                        "Pour que le champ s'adapte à la hauteur du texte, "
                        'entrez 0.',
                  ),
                ),
                const StringInput(
                  id: 'invalidRegexMessage',
                  uiSettings: StringInputUiSettings(
                    labelText: 'Message en cas de regex invalide',
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
