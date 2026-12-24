## Customize Makefile settings for ppo
## 
## If you need to customize your Makefile, make
## changes here rather than in the main Makefile


# ----------------------------------------
# Overwrite import modules
# ----------------------------------------
# Since ODK 1.7 the mirror rules only exist with MIR=true, so this
# rule must not be defined when imports are not being refreshed.
ifeq ($(IMP),true)
# ODK 1.7 no longer provides this rule; the import rule below uses it.
$(IMPORTDIR)/merged_terms_combined.txt: $(ALL_TERMS) $(IMPORTSEED)
	cat $^ | grep -v ^# | sort | uniq > $@

$(IMPORTDIR)/merged_import.owl: $(MIRRORDIR)/merged.owl $(IMPORTDIR)/merged_terms_combined.txt
	if [ $(IMP) = true ]; then $(ROBOT) merge -i $< \
		extract -T $(IMPORTDIR)/merged_terms_combined.txt --force true --copy-ontology-annotations true --individuals include --method BOT \
		remove $(patsubst %, --term %, $(ANNOTATION_PROPERTIES)) -T $(IMPORTDIR)/merged_terms_combined.txt --select "self ancestors" --select "self equivalents" --select complement \
		query --update ../sparql/inject-subset-declaration.ru --update ../sparql/inject-synonymtype-declaration.ru --update ../sparql/postprocess-module.ru \
		$(ANNOTATE_CONVERT_FILE); fi
endif # IMP=true


# ----------------------------------------
# Custom reports
# ----------------------------------------

# Create a report listing all the phenological traits and their superclasses.
.PHONY: trait-list
trait-list: $(REPORTDIR)/traits.tsv

$(REPORTDIR)/traits.tsv: $(RELEASEDIR)/ppo.owl $(SPARQLDIR)/list-trait-superclasses.sparql
	$(ROBOT) query -i $< --query $(SPARQLDIR)/list-trait-superclasses.sparql $@
