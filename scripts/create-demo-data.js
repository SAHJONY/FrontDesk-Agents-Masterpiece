import { createClient } from '@supabase/supabase-js';
import * as fs from 'fs';

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseAnonKey = process.env.SUPABASE_ANON_KEY;
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceKey) {
  console.error('Supabase environment variables missing');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseServiceKey);

async function run() {
  // Create a sample contact
  const { data: contact, error: contactError } = await supabase
    .from('contacts')
    .insert({
      name: 'Demo Contact',
      phone: '+15551234567',
      email: 'demo@example.com',
    })
    .single();

  if (contactError) {
    console.error('Error creating contact:', contactError.message);
    return;
  }
  console.log('Created contact:', contact);

  // Create a sample pipeline
  const { data: pipeline, error: pipelineError } = await supabase
    .from('pipelines')
    .insert({
      name: 'Demo Pipeline',
      description: 'Demo pipeline for testing',
    })
    .single();

  if (pipelineError) {
    console.error('Error creating pipeline:', pipelineError.message);
    return;
  }
  console.log('Created pipeline:', pipeline);

  // Add contact to pipeline (example relationship table contact_pipeline)
  if (pipeline && contact) {
    const { error: linkError } = await supabase
      .from('contact_pipeline')
      .insert({ contact_id: contact.id, pipeline_id: pipeline.id });
    if (linkError) {
      console.error('Error linking contact to pipeline:', linkError.message);
    } else {
      console.log('Linked contact to pipeline');
    }
  }
}

run();
